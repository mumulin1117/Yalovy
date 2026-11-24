# Yalovy H5 登录注册接入

当前注册模块使用 `New_login_dist` 的 Face5 仅活体流程。启动、登录注册与 B 协议继续读取 `AnniversaryMemoir` 的正式配置。五个注册 API 的路径和字段沿用 H5 原始格式。

新项目的配置入口、复用范围与迁移步骤见 `ProjectIntegration.md`。项目专属展示常量集中在 `AboutYalo/yalovy-project.js`，接口环境仍以 `AnniversaryMemoir` 为唯一来源。

## 资源与边界

App 内的 `index.html` 来自 Face5。在 face-config 之后、编译模块之前加载 `yalovy-api.js` 和 `yalovy-native.js`，并加载 Yalovy 主题。

AWS runtime JS/CSS 与 Face5 交付物逐字节一致。由于附件只有构建产物，本次在副本中将年龄说明和隐私／服务条款替换为项目现有文案。注册业务和新版页内导航逻辑保持 Face5 原样。

继续使用 Yalovy 原配色、Logo、启动图、状态页和底部宠物转场。A 面的邮箱登录沿用原资料匹配，昵称注册使用单独的本地资料键。

## 网络协议

正式登录注册域名为 `https://yalovymuse.online`，appId `39400055`，appVersion 自动读取项目的 `CFBundleShortVersionString`。设备号沿用现有 Keychain 持久化值，不重新生成。B 域名、消息与验单说明见 `EnvironmentConfiguration.md`。

H5 与原生 HTTP 使用下面五个原始路径：

- Open：`POST /client/face-verification/open`
- 新老用户检查：`POST /client/face-verification/user-status`
- Session：`POST /client/face-verification/session`
- Result：`POST /client/face-verification/result`
- Decline：`POST /client/face-verification/decline`

入口 Query 提供正式 `appId`、`appVersion`、`deviceId` 和可选 `pushToken`。H5 保留原始 Header 和 JSON，经 UTF-8/base64 交给原生后逐字节发送；服务响应字段、第三方凭据及未知嵌套对象原样透传。

`yalovy-api.js` 在编译模块初始化前，校验原生环境标记、Query 身份和五个原始路径后同步 face 配置。只有有效原生消息桥可以启用该上下文；普通浏览器或无效上下文仍使用 `face-config.js`。`yalovy-native.js` 的转运、展示身份和 SDK 元数据逻辑不变，不解析或复制 SDK 视频流，不注入额外按钮。

## 页面与会话

1. 原 Host 加载 `AboutYalo/bootstrap.html`，使用同一持久化设备 Query 调用 Open，按返回 `h5Url` 交接，不以 isNewUser 分流。
2. 服务器欢迎页发送原有 `yalovyWelcome` v1 消息后，进入新版登录注册首页。
3. 注册从昵称开始，将昵称原样放在 `email` 字段查询新老用户。老用户使用 Open 返回的地址。新用户继续生日、年龄说明和活体认证。独立登录页继续使用邮箱和密码。
4. Got it 后才请求 Session；明确 consent 和完整有效服务响应才授权相机。认证失败及取消沿用新版 UI，不交接 `openUrl`。Decline 的 `42216` 响应保持原样。
5. 正常认证成功后按 Face5 规则补调一次无密码 Open，最多等约一秒，使用 Result 的地址。原生将其 URL、longtoken 和展示身份绑定到同一请求，补调 Open 的响应不参与交接。已认证的 Session 则使用随后 Open 的地址。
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

校验记录见 `RegistrationIntegration.json`。离线流程使用模拟服务响应和模拟采集结果，正式环境的活体认证需要真机与有效签名。
