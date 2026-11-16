# Yalovy H5 登录注册接入

当前版本以 2026-11-13 的新版 dist 2 为基线，保留仅活体流程。启动、登录注册与 B 协议由 `AnniversaryMemoir.Environment.isDebug` 统一选环境；测试契约来自 `test-12211337.txt`，正式环境保留新版 v2 契约。参考照片上传和修改编译模块的接入方式不再使用。

新项目的配置入口、复用范围与迁移步骤见 `ProjectIntegration.md`。项目专属展示常量集中在 `AboutYalo/yalovy-project.js`，接口环境仍以 `AnniversaryMemoir` 为唯一来源。

## 资源与边界

本次环境适配只更新 App 的 `Yalovy/yalovyui/RegistrationWelcome/AboutYalo`，不改外部 `dist 2` 原始交付物。`index.html` 在原配置之后、编译模块之前引用 `AboutYalo/yalovy-api.js` 和 `AboutYalo/yalovy-native.js`。

新版注册编译模块、AWS runtime JS/CSS 均以迁移前的个性化新版包为基线，保持逐字节一致。Yalovy 文案、协议、配色、App Logo 和邮箱图标主题保留；旧 upload 资源和独立 legal 数据脚本已退休，新版协议正文保留在其原有编译数据对象中。

AboutYalo 的加载、宠物动画、状态页和启动图保持原样。展示会话脚本仅将项目常量改为读取 `yalovy-project.js`；默认资料、账户选择、恢复和退出流程保留。原 A 业务、Amy 档案及余额、宠物内容、钱包、支付、长连接和 Keychain 设备记录不改写。

## 网络协议

`isDebug=false`：`https://yalovymuse.online`，appId `39400055`，服务版本仍为 `1.0.0`，正式契约不变。`isDebug=true`：`https://getaway.d9venk431vi8tyj0ubz5.shop`，appId `12211337`，版本取当前 App 的实际 `CFBundleShortVersionString`。设备号在两环境共用现有 Keychain 持久化值，不重新生成。配置及验证说明见 `EnvironmentConfiguration.md`。

H5 和原生消息桥始终使用下面五个原始路径作为路由语义；测试环境的实际 HTTP 路径由原生按文档映射，正式环境直接使用原路径：

- Open：`POST /client/face-verification/open`
- 邮箱检查：`POST /client/face-verification/user-status`
- Session：`POST /client/face-verification/session`
- Result：`POST /client/face-verification/result`
- Decline：`POST /client/face-verification/decline`

入口 Query 提供同一环境的 `appId`、`appVersion`、`deviceId` 和可选 `pushToken`。H5 保留原始 Header 和 JSON，经 UTF-8/base64 交给原生；正式环境逐字节发送，测试环境仅在 HTTP 边界转换文档明确的顶层 Header/JSON 字段，并将响应外层还原为 H5 语义。第三方凭据、AWS 参数值和未知嵌套对象不递归改写。测试契约不在 Open/user-status 发送密码，Result 仍按原 H5 输入提交可选密码；不把邮箱命中当作密码认证。

`yalovy-api.js` 在编译模块初始化前，校验原生环境标记、Query 身份和五个原始路径后同步 face 配置。只有有效原生消息桥可以启用该上下文；普通浏览器或无效上下文仍使用 `face-config.js`。`yalovy-native.js` 的转运、展示身份和 SDK 元数据逻辑不变，不解析或复制 SDK 视频流，不注入额外按钮。

## 页面与会话

1. 原 Host 加载 `AboutYalo/bootstrap.html`，使用同一持久化设备 Query 调用 Open，按返回 `h5Url` 交接，不以 isNewUser 分流。
2. 服务器欢迎页发送原有 `yalovyWelcome` v1 消息后，进入新版登录注册首页。
3. 登录及注册保留新版全部步骤、校验、邮箱已有账号提示、导航、错误和重试策略；不再修改编译函数或移除 isNewUser 分支。
4. Got it 后才请求 Session；明确 consent 和完整有效服务响应才授权相机。认证失败及取消沿用新版 UI，不交接 `openUrl`。Decline 的 `42216` 响应保持原样。
5. 成功 Open/Result 的准确服务器地址由 `openUrl` 交接；展示资料通过同一请求 UUID 的 `handoff` 绑定，不携带密码、token 或验证状态。
6. 服务器社区准则消息、A 展示会话注入、原数据恢复、延迟旧 splash 路由拦截、退出和成功删除监听继续使用原实现。

启动 H5 及没有可见 H5 的原生后台 Open 保留每次独立超时、失败间隔 1.5 秒、成功或离页/取消即停止的重试。该规则不替换新版登录注册内部的请求或轮询策略。

## 原生桥与加载

`yalovyRegistration` 的 request/cancel/handoff/trace 名称不变。请求新增内部 `protocol: 2` 和原始 Header 字典，原生校验版本、五端点、Query 身份、JSON MIME、128 KiB 请求/2 MiB 响应和重定向边界。协议号和桥字段不会添加到 HTTP JSON。

本地 index/bootstrap 主文档、当前 WebView、主帧及可见性校验保留。Session 相机窗口和 Open/Result 导航地址只在当前有效响应后设置；Decline 撤销相机窗口。`yalovyPage` 仍仅允许精确的 status 主文档驱动已有 retry/back 或绑定 UUID 的有限单调牵引进度。

共享加载动画继续采用底部宠物陪跑与真实目标页面牵引。250ms 显示延迟、5 秒慢网提示、offline/online 提示、Safe Area、减少动态效果、phase 交接及已就绪目标的视觉兜底不变。公共 WebView 播放配置与 Host 交接动作已集中复用；A 资源准备位于 `CoatPortrait.journalEntry()`，B 支付和长连接逻辑保留。

## 验证

```sh
node Yalovy/yalovyui/Verification/ApiChecks.cjs
node Yalovy/yalovyui/Verification/OpenRetryChecks.cjs
node Yalovy/yalovyui/Verification/ScriptChecks.cjs
node Yalovy/yalovyui/Verification/LoadingChecks.cjs
bash Yalovy/yalovyui/Verification/RunEnvironmentChecks.sh
```

检查覆盖原始字段和字节、user-status、缺少/重复/不一致身份 Header、取消及晚回调、启动重试、UUID 展示交接、加载/牵引、Amy/业务数据、会话恢复、退出和删除。另用隔离的真实 UIKit/WKWebView 容器与 URLProtocol 模拟响应验证新版资源和实际原生桥，并编译完整 App。

本次项目整理验证：normal 196 项、test 228 项、原生传输/隐私 192 项；H5 API 90 项、启动重试 74 项、加载 106 项、测试按钮适配 43 项及展示会话/另一项目配置检查通过。Debug / Release 完整构建通过，两个 App 内的全部 42 个 H5 资源与工作区一致；编译模块和 AWS runtime 摘要检查通过。未访问真实后台、创建活体会话、发起购买或安装真机。最新记录位于 `RegistrationIntegration.json` 的 `verification.projectOrganization`。

此前环境统一的真机记录：已安装到 iPhonex，测试项目 12211337 的混淆 Open 返回 HTTP 200、业务码 0；随后 Ably 换令牌返回 HTTP 401 / code 40104（签名时间戳超出有效窗口），当时需要后台更新凭据或校准签名服务时间，不能视为 B 长连接验收通过。这是历史记录，本次未重测。原始 H5 源码/构建配置未提供，本次也未重建 H5 编译模块。
