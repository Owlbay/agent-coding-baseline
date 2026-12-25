# 切换器

压测和比较方案共用。整段复制，只改传入的 `groups` 和 `onChange`，不改外观。它放在 Shadow DOM 里，项目的样式影响不到它，它也不影响项目。

```js
function labPicker({ groups, onChange, replay = false, position = 'bottom' }) {
  const views = groups.flatMap((g) => g.views);
  const param = 'lab';
  let current = -1, run = 0;

  const el = (tag, props = {}, ...children) => {
    const node = Object.assign(document.createElement(tag), props);
    node.append(...children);
    return node;
  };
  const host = document.createElement('ui-lab-picker');
  const sheet = new CSSStyleSheet();
  sheet.replaceSync(`
    :host { all: initial; position: fixed; inset: ${position === 'top' ? '24px 0 auto' : 'auto 0 24px'};
      z-index: 2147483647; display: flex; justify-content: center; pointer-events: none; }
    :host([hidden]) { display: none; }
    nav { display: flex; align-items: center; gap: 12px; box-sizing: border-box; max-width: calc(100vw - 24px);
      padding: 6px 10px; overflow-x: auto; scrollbar-width: none; pointer-events: auto; border-radius: 14px;
      background: rgb(20 20 20 / .94); box-shadow: inset 0 0 0 1px rgb(255 255 255 / .12), 0 8px 24px rgb(0 0 0 / .24);
      font: 13px/1 system-ui, sans-serif; color: rgb(255 255 255 / .7); user-select: none; }
    div { display: flex; flex: none; align-items: center; gap: 2px; }
    span { padding-inline: 4px; white-space: nowrap; }
    button { all: unset; box-sizing: border-box; flex: none; min-height: 32px; padding: 0 12px; border-radius: 8px;
      line-height: 32px; white-space: nowrap; cursor: pointer; }
    button:hover { color: #fff; }
    button[aria-pressed="true"] { background: rgb(255 255 255 / .2); color: #fff; }
    button:focus-visible { outline: 2px solid #fff; outline-offset: -2px; }
    @media (pointer: coarse) { button { min-height: 44px; line-height: 44px; } }
  `);

  const buttons = views.map((view, i) =>
    el('button', { type: 'button', textContent: view.label, onclick: () => show(i) }));
  const nav = el('nav', { ariaLabel: '切换显示' }, ...groups.map((group) => {
    const box = el('div', {}, el('span', { textContent: group.label, ariaHidden: 'true' }),
      ...group.views.map((view) => buttons[views.indexOf(view)]));
    box.setAttribute('role', 'group');
    box.setAttribute('aria-label', group.label);
    return box;
  }));
  if (replay) nav.append(el('button', { type: 'button', textContent: '重放', onclick: () => show(current) }));
  const root = host.attachShadow({ mode: 'open' });
  root.adoptedStyleSheets = [sheet];
  root.append(nav);

  function show(i) {
    current = i;
    buttons.forEach((button, j) => button.setAttribute('aria-pressed', String(i === j)));
    const url = new URL(location.href);
    url.searchParams.set(param, views[i].id);
    history.replaceState(history.state, '', url);
    onChange(views[i].id, ++run);
    const a = buttons[i].getBoundingClientRect(), b = nav.getBoundingClientRect();
    if (a.left < b.left) nav.scrollLeft -= b.left - a.left + 10;
    if (a.right > b.right) nav.scrollLeft += a.right - b.right + 10;
  }

  function onKey(e) {
    const from = e.composedPath()[0];
    if (e.defaultPrevented || e.metaKey || e.ctrlKey || e.altKey || e.shiftKey) return;
    if (from instanceof Element && (from.matches('input, textarea, select') || from.isContentEditable)) return;
    const n = views.length, key = e.key.toLowerCase();
    if (key === 'arrowright') show((current + 1) % n);
    else if (key === 'arrowleft') show((current - 1 + n) % n);
    else if (/^[1-9]$/.test(key) && +key <= n) show(+key - 1);
    else if (key === 'r') show(current);
    else if (key === 'h') host.hidden = !host.hidden;
    else return;
    e.preventDefault();
  }

  document.body.append(host);
  window.addEventListener('keydown', onKey);
  show(Math.max(0, views.findIndex((v) => v.id === new URLSearchParams(location.search).get(param))));
  return () => { window.removeEventListener('keydown', onKey); host.remove(); };
}
```

按键：`←` `→` 依次切换，`1`–`9` 直接跳到，`R` 重放当前这个，`H` 隐藏或显示切换器（截图用）。焦点在输入框里，或组件自己处理了按键时，不切换。弹窗挡住切换器时，按键仍然有效。

## 接上内容

`onChange(id, run)` 在首次显示、切换和重放时调用。每次都重新创建内容，进场动画才会重放，上一个视图的状态也不会带过来。

```js
const stage = document.querySelector('#stage');
const render = { demo: () => card(demo), worst: () => card(worst), empty: () => list([]) }; // 各返回一个新元素
labPicker({
  groups: [
    { label: '数据', views: [{ id: 'demo', label: '演示数据' }, { id: 'worst', label: '最坏数据' }] },
    { label: '数量', views: [{ id: 'empty', label: '空' }] },
  ],
  onChange: (id) => stage.replaceChildren(render[id]()),
});
```

React 里 `groups` 写在组件外；用 `run` 当 `key`，切换时会重新挂载。其他框架同理，离开页面时调用返回的函数清理：

```jsx
const [view, setView] = useState(null);
useEffect(() => labPicker({ groups, onChange: (id, run) => setView({ id, run }) }), []);
return view && <Stage key={view.run} id={view.id} />;
```

- `id` 用英文且不重复，会出现在网址里：`?lab=worst`。比较方案时，组名写主轴，如“密度”。
- 组件本身在屏幕底部（提示、底部面板）时传 `position: 'top'`。有进场动画时传 `replay: true`。
