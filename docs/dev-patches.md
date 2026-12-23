# Dev patches merged into release/2.0

# 本机 dev 环境的改动（2026-11-11）

## 1. api-initializers/user-cosmetics.js —— 停掉 user-profile-primary 上的 LiveSync

原文第 110 行 `api.renderInOutlet("user-profile-primary", UserCosmeticsLiveSync);` 已注释。

原因：这个组件在个人页会让页面无限重渲染，body 一直停在 `still-loading`，
`#main-container` 高度 0，活动列表永不出现。二分验证：只挂它一个就复现，
只禁它一个就恢复。头像框/名牌/卡片装饰的渲染与 `frames.css` 都正常，
只少了「在同一页面内实时同步别人改装扮」这一条（切页或刷新照样同步）。

改回方法：删掉行首的 `// PATCHED (loop): ` 前缀。
