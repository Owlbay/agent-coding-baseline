---
name: write-swift
description: 编写、审查或迁移 Swift 代码时使用：Swift 6 并发与数据竞争报错（@concurrent、actor、Sendable、任务组）、some 与 any、协议派发、错误处理、引用环与对象生命周期、Swift Testing。
---

# 写 Swift

默认从最简单、最静态、单线程的写法开始；说得出理由，才引入并发、引用语义、`any` 或不安全指针。
动手前看 `swift --version` 和项目的构建设置：下面的并发规则按 Swift 6.2 起、开启 `NonisolatedNonsendingByDefault` 的模型写。

## 并发

按顺序升级，不跳步：主线程同步代码 → 用 `async`/`await` 等网络和磁盘 → Instruments 显示卡顿后用 `@concurrent` 挪走计算 → 状态在主线程上造成频繁来回切换时才用 `actor`。先改算法，仍不够再并发。

构建设置：Xcode 开启 Approachable Concurrency，应用和界面模块把 Default Actor Isolation 设为 MainActor；SwiftPM 对应 `.enableUpcomingFeature("NonisolatedNonsendingByDefault")` 和 `.defaultIsolation(MainActor.self)`。通用库不要默认主线程，公开 API 用 `nonisolated`。

开启上述模型后，`nonisolated` 的 `async` 函数在调用方的 actor 上运行，加 `async` 并不会离开主线程。

- `@concurrent`：总是切到并发线程池，用于自己的重计算。
- `nonisolated`：跟随调用方，库 API 的默认选择。

```swift
nonisolated struct PhotoProcessor {
  @concurrent
  func process(_ data: Data) async -> ProcessedPhoto {
    async let sticker = extractSticker(data)
    async let colors = extractColors(data)
    return await ProcessedPhoto(sticker: sticker, colors: colors)
  }
}
```

### 挂起与重入

`await` 之后状态可能已经变了，线程也可能换了：重新检查前提；不跨 `await` 持锁、用信号量或依赖线程本地存储。
actor 只保证互斥，不保证事务，也不保证先进先出（需要顺序时用单个任务或 `AsyncStream`）。“查缓存 → 下载 → 写缓存”会让两个调用重复下载，要合并进行中的请求：

```swift
actor Loader {
  private var cache: [URL: Data] = [:]
  private var inFlight: [URL: Task<Data, any Error>] = [:]

  func data(from url: URL) async throws -> Data {
    if let hit = cache[url] { return hit }
    if let task = inFlight[url] { return try await task.value }
    let task = Task { try await URLSession.shared.data(from: url).0 }
    inFlight[url] = task
    defer { inFlight[url] = nil }
    let data = try await task.value
    cache[url] = data
    return data
  }
}
```

### 任务

- 个数固定用 `async let`，个数动态用任务组；子任务没有返回值用 `withDiscardingTaskGroup`。
- 任务组要限流：先开 N 个，完成一个再补一个。
- `withThrowingTaskGroup` 里子任务抛错，要等取结果时错误抛出组体才取消其他任务；没取的错误被丢弃。`withThrowingDiscardingTaskGroup` 在首个错误时就取消。
- `Task {}` 只用于没有对应作用域的工作，取消要自己管。`Task.detached` 不继承隔离、优先级和任务局部值，几乎不用。
- 取消是协作式的：耗时工作前查 `Task.checkCancellation()`。`withTaskCancellationHandler` 的处理闭包与主体并发执行，已取消时立即执行，共享状态要用锁或原子量保护。
- continuation 在每条路径上恰好恢复一次：漏掉会永远挂起，重复会崩溃。存起来的，恢复后置 `nil`。

### Sendable 与数据竞争

- `public` 类型不会自动推断 `Sendable`，要显式声明。
- 模型类多数既不标 `@MainActor` 也不标 `Sendable`；要离开主线程就标 `nonisolated`。
- 非 `Sendable` 对象可以交给另一个隔离域，前提是交出后不再碰它。

修数据竞争按顺序试：不共享（每个任务用自己的实例）→ 改成 `Sendable` 值类型 → 隔离到某个 actor → `Mutex`/`Atomic`（`Synchronization` 模块，`Mutex` 需 macOS 15、iOS 18）。`@unchecked Sendable` 只给内部确有同步的类型。
全局和静态变量依次考虑：`let`、`@MainActor`、`Mutex`，最后才是 `nonisolated(unsafe)`。
旧的代理回调：协议是自己的就给它标 `@MainActor`；否则方法标 `nonisolated`，内部用 `MainActor.assumeIsolated {}`（不在主线程会直接崩溃，不会切换过去）。
迁移到 Swift 6：逐个目标开启完整并发检查（先应用层），清完警告再切语言模式；不和大重构混做。

### SwiftUI

- `View` 及其 `@State` 在主线程上。
- `visualEffect`、`Shape.path(in:)`、`Layout`、`onGeometryChange` 等的闭包可能在后台执行：只捕获需要的值，不捕获 `self`。
- 和手势、滚动同帧的状态变更（`withAnimation`）直接写在同步回调里，之后的耗时工作才开 `Task`。

```swift
.visualEffect { [pulse] effect, _ in
  effect.blur(radius: pulse ? 2 : 0)
}
```

## some、any 与协议

- 默认 `some P`（泛型，底层类型固定）；要混存多种类型或运行时更换类型才用 `any P`。
- `any P` 上不能调用以未约束关联类型为参数的方法：把它传给接收 `some P` 的函数，在里面调用。
- 只写在协议扩展里的方法是静态派发，经 `any P` 或泛型调用时不会走遵循类型的同名实现。要允许定制，就把它列为协议要求。
- 出现重复代码后再抽协议；所有类型都用同一实现时，写受约束的扩展即可。

## 错误处理

- 可恢复的失败用 `throw`；程序员错误用 `precondition`/`fatalError`。
- 错误用带关联值的枚举，带上定位问题所需的信息。
- 类型化抛出 `throws(E)` 用于模块内部、转发错误的泛型代码和受限环境；公开 API 用无类型 `throws`，以便日后更换错误类型。
- 强制解包只用在说得清不变量的地方。

## 内存

- 对象只保证活到最后一次使用，不是到右花括号；依赖 `deinit` 时机的代码是缺陷。
- `weak` 只用来断引用环。强持有者最后一次使用后，读 `weak` 可能已是 `nil`，用 `if let` 会静默跳过逻辑。
- 优先消除环（把共享数据抽到第三个对象）；`withExtendedLifetime` 只当补丁。
- 结构体里有可变的引用类型属性时，副本共享该对象。要么让它不可变，要么私有化并写时复制（只加转发的计算属性没有用）：

```swift
struct Material {
  private var texture: Texture  // class

  var color: String {
    get { texture.color }
    set {
      if !isKnownUniquelyReferenced(&texture) { texture = Texture(copying: texture) }
      texture.color = newValue
    }
  }
}
```

## 测试

新测试用 Swift Testing；UI 自动化、性能指标和需要 Objective-C 的测试仍用 XCTest。

- `#expect` 直接写表达式；失败后无法继续或要解包时用 `try #require`。
- 套件用 `struct`，每个测试一个新实例，准备工作放 `init`。
- 测试默认并行且顺序随机：先消除相互依赖，实在不能并行才加 `.serialized`。
- 多组输入用 `@Test(arguments:)`。传两个集合得到笛卡尔积，要一一配对用 `zip`。
- `confirmation` 不会等待：闭包返回时回调次数不对就失败。稍后才回调的接口用 continuation 等它。
- 暂时停用写 `.disabled("原因")`，不注释掉；外部原因导致的失败用 `withKnownIssue`，问题消失时它会提醒。
- `precondition`/`fatalError` 路径用 `await #expect(processExitsWith: .failure) {}`（6.2 起，不支持 iOS 模拟器和真机）。

```swift
@Test(arguments: zip([1, 2], [10, 20]))
func total(count: Int, expected: Int) throws {
  let price = try #require([10].first)
  #expect(count * price == expected)
}
```
