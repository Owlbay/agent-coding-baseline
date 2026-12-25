# 手势、弹簧和中途打断

拖动时画面跟着手指，松手后接着手指的速度走，任何时候都能再抓住。

## 拖动

1. **按下**：记下手指在元素里的偏移，不把元素中心吸到手指上。元素正在移动时，先读它当前的位置并停在那里，再开始拖。
2. **判断方向**：移动约 10px 后再决定是拖动、滚动还是点击。同一方向上还有滚动区时，内容滚到头才开始拖。
3. **接管**：确定是拖动后调用 `setPointerCapture`，手指移出元素也能继续。只认第一根手指，忽略其他 `pointerId`。
4. **跟随**：一比一移动，直接写元素的 `transform`，不加过渡，不经过组件状态。
5. **松手**：用最近约 100ms 的移动算速度，不用全程平均，否则停顿后再甩会算错。按下面的落点决定去哪。
6. **取消**：`pointercancel` 也要收尾，按松手处理或回到原位。拖动过后，屏蔽随之而来的那次 `click`。

`touch-action` 要在按下之前就写好：横向拖动用 `pan-y`，留住页面的竖向滚动；竖向拖动的把手用 `none`。不写时，浏览器会接管滚动并发出 `pointercancel`。

拖动不能是唯一的办法：另给按钮，键盘也能完成。

## 松手后去哪

不看松手时的位置，看照现在的速度会滑到哪，再选离落点最近的停靠点。轻甩一下就能关闭；往回甩则留下。

```js
// velocity 单位 px/s，带正负号；0.998 接近普通滚动的手感，0.99 更快停下
function project(velocity, rate = 0.998) {
  return (velocity / 1000) * rate / (1 - rate);
}
const landing = position + project(velocity);
const target = stops.reduce((a, b) => (Math.abs(b - landing) < Math.abs(a - landing) ? b : a));
```

## 拖过边界

越拉越沉，不要突然停住。松手后回到边界。

```js
// overshoot：超出边界的距离，带正负号；size：元素在这个方向上的尺寸
function rubberband(overshoot, size, k = 0.55) {
  return (overshoot * size * k) / (size + k * Math.abs(overshoot));
}
```

## 弹簧

用户能抓住、能反向的移动用弹簧：改目标时，它从当前位置和当前速度继续。

| 场合 | 回弹 `bounce` | `duration` |
|---|---|---|
| 页面里的元素移动、归位 | 0 | 0.4 |
| 抽屉等弹层归位 | 0 | 0.3 |
| 松手时带着速度 | 0.2 | 同上 |

- 数值对应 Motion 的 `{ type: 'spring', bounce, duration }`。只有手势带着速度时才回弹，菜单和对话框不回弹。弹簧的 `duration` 是看起来停下的时间，之后还有很小的余动。
- 把松手速度交给弹簧。Motion 的 `velocity` 直接收 px/s；有的库要相对速度，用速度除以剩余距离，剩余距离接近 0 时按 0 处理。
- 横竖两个方向各用一个弹簧，否则斜着甩时会不同步。
- 不用 Motion 的 `damping` 去套“阻尼比”：它是物理系数，两者不是一个量。

项目没有弹簧库时，不为此安装：松手后加上 `transition: transform 320ms var(--ease-drawer)` 走到目标，剩余距离短或速度快时缩短到约 200ms。再次按下时，用 `new DOMMatrix(getComputedStyle(el).transform)` 读出当前位置，关掉过渡，从那里开始拖。

## 减少动态效果

拖动本身照常跟手，因为是用户自己在移动。松手后直接到位或只变透明度，不回弹，不做惯性。
