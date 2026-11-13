# Yalovy AboutYalo 接入（新版 dist 2）

本包包含新版 H5 和 Yalovy 的 AboutYalo 容器适配。入口仍是 `index.html`，启动入口为 `AboutYalo/bootstrap.html`。App 中的对应资源目录为 `RegistrationWelcome`。

## 本次迁移边界

- 沿用既有 `loading.js`、`pet-runner.js`、状态页、启动背景和 `yalovy-journal-session.js`。加载动画、真实页面牵引、展示会话恢复、退出及删除处理不变。
- `index.html` 只增加 AboutYalo 的两个外部脚本引用；其中的新版注册编译模块逐字节保留。`assets/face-runtime.js` 和 `assets/face-runtime.css` 不修改。
- 原先确认的 Yalovy 文案、隐私政策、用户协议、App Logo、黑绿配色和邮箱图标颜色继续保留。
- AboutYalo 网络层不再转换混淆字段、不上传参考照片，也不注入照片页按钮。

## HTTP 协议

App 内的域名与项目身份统一由 `AnniversaryMemoir.Environment.isDebug` 选择；普通浏览器预览仍使用 `config/face-config.js` 的正式域名。H5 路径和配置键沿用新版原始语义：

- `openPath`: `/client/face-verification/open`
- `userStatusPath`: `/client/face-verification/user-status`
- `sessionPath`: `/client/face-verification/session`
- `resultPath`: `/client/face-verification/result`
- `declinePath`: `/client/face-verification/decline`

宿主通过入口 Query 传入同一环境的 `appId`、`appVersion`、`deviceId` 和可选的 `pushToken`，均位于 `#` 之前。只有有效原生桥、明确的 `registrationEnvironment` 和匹配 Query 的完整上下文才会同步 face 配置；旧上下文、无效配置及普通浏览器保留随包配置。编译模块读取配置前同步，模块本身不修改。

H5 到原生桥保留原始 Header 和 JSON 文本。正式环境按原字节发送；测试环境在原生 HTTP 边界按 `test-12211337.txt` 转换顶层 Header/字段/路径，响应还原为 H5 的原始语义，凭据内部不转换。测试 Open/user-status 不发送密码，Result 可提交可选密码；页面输入和仅活体流程不变。

## 原生桥版本

须配套本次更新的 `YalovyRegistrationService.swift` 与 `YalovyRegistrationController.swift`。旧版只认识混淆接口和图片上传的网络桥不能单独承载此包。

`yalovyRegistration` 仍支持 `request`、`cancel`、`handoff`、`trace`。请求消息增加内部标识 `protocol: 2`，并传入原始 `headers`；这些桥字段不进入 HTTP 请求 JSON。原生只允许本地、可见的 index/bootstrap 主文档访问五个固定端点，校验请求身份与持久化设备一致，保留大小、取消和重定向边界。

展示身份仍仅包含 email/nickname/birthday，并绑定当前成功 Open/Result 请求 UUID；不将密码、token 或认证结论写入展示资料。`openUrl` 仍只接收服务器返回的确切 HTTPS 地址。

## 流程

注册和登录完全沿用新版主脚本：user-status 检查邮箱、注册资料步骤、认证说明、Tips、Got it、session、AWS 采集及结果处理均不改写。Tips 阅读期间不创建会话或访问相机；原生仅在明确 consent 和完整有效 session 后开放相机窗口。失败和取消保留新版提示，不调用 `openUrl`；取消的 `code=42216` 不解释为认证成功。

启动 bootstrap 保留 AboutYalo 的 1.5 秒失败重试及离页取消，原生后台 Open 刷新使用同一环境协议。该启动重试不会替换或截断新版登录/注册主脚本自身的重试策略。

## 验证范围

本次检查覆盖原始请求字节和响应字段、请求 UUID 身份交接、取消、启动重试、既有加载和会话恢复，以及真实 UIKit/WKWebView 容器内的模拟网络流程。业务数据和 AWS 采集使用原包资源，不发送真实后端请求、不创建真实 AWS 会话、不执行支付。

原始 H5 源码与构建工程未随包提供；本次保留已交付的注册编译模块，只迁入外围适配脚本和资源。
