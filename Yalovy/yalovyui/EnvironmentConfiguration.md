# Yalovy 环境切换

只修改 `AnniversaryMemoir.swift` 内的 `Environment.isDebug`，重新编译运行即可。该值独立于 Xcode 的 Debug / Release 配置。

新项目迁移及项目专属 H5 展示配置见 `ProjectIntegration.md`；`AboutYalo/yalovy-project.js` 不保存第二套接口环境。

- `false`：现有正式人脸服务 `yalovymuse.online`，App ID `39400055`，正式 B 服务 `yalo.zuid600r.link`。
- `true`：`test-12211337.txt` 的人脸服务 `getaway.d9venk431vi8tyj0ubz5.shop`，App ID `12211337`，现有测试 B 服务 `api.zwwtesttop.top`。

两套配置都集中在 `test` / `normal` 中：`registration` 管启动和登录注册协议，其余部分管理 B 订阅确认、消息桥、支付回传及验单。不要再单独修改 H5 的域名或 App ID。后端下发的 B H5、凭据及消息协议也应属于对应环境。

## API 契约

正式环境保留原五接口的路径、Header、JSON 字节和未知字段。服务版本仍为原配置 `1.0.0`，避免改变现有正式入口的版本规则。

测试环境使用文档 Revision 1 的混淆路径、Header 和顶层字段，版本取当前 App 实际版本（当前工程为 `1.2`）。H5 仍使用原始字段及原始路由语义，由原生网络边界转换：

- Open：`/simple3/echo/cinder/mosaic/simplex`。
- user-status：`/demo9/drift/canvas/petal`。
- Session：`/spark6/simple/fresh`。
- Result：`/calm3/echo/horizon`。
- Decline：`/practice5/tundra/simplex/tundra/canvas`。

公共 Header 使用 `calmDemoQuiet`、`nexusPlainFable`、`horizonSimpleFriendly`。可选 pushToken 沿用 JSON，由当前请求携带，不读取或补充旧 token。测试 Open/user-status 按文档不发送密码；Result 可提交页面暂存密码。字段和 Header 均不可同时混用原名与别名。

测试响应只还原外层键名；`longtoken` 内部对象、签名、capability、AWS 参数值和未知嵌套数据保持原样。业务失败码、HTTP 状态、PENDING 轮询、取消及 URL 校验继续使用原有机制。

用户确认测试项目使用仅活体模式。文档另外列出的照片上传、活体加照片比对、仅人像模式不在本次范围，不增加页面或 AWS 会话创建时机。

## 页面及消息桥

启动 bootstrap → 新 Open 返回准确 H5 → 欢迎页消息 → 登录注册 → 成功 Open/Result 返回准确 H5。社区准则消息后进入原 A 主界面，退出回登录注册页。服务器选择页面，客户端不增加 A/B 判断。

- `yalovyRegistration` request/cancel/handoff/trace v2 不变，只允许精确本地入口主文档。
- 环境上下文由现有 `__YALOVY_CONTEXT__` 注入；AboutYalo 在编译模块读取 face 配置前验证并同步。普通浏览器预览继续使用原随包配置。
- `openUrl` 仍只接受当前成功请求返回的准确 HTTPS URL；展示资料保持同一 UUID 绑定。
- `yalovyWelcome`、`yalovyCommunityRules`、`yalovyPage`、原 B 支付和外跳消息不改协议。
- 原注册编译模块、页面元素、AWS runtime、宠物加载/牵引、原 A 业务和 Amy 数据保持原样。

### 测试欢迎页和社区规则页

测试项目提供的 `welcome.html` 和 `guide.html` 都调用 `ReactNativeWebView.postMessage('enter')`。`isDebug=true` 时，两个远程 WebView 容器通过现有 Resources helper 在主文档开始时安装 `AboutYalo/yalovy-test-entry.js`，复用已有 v1 消息桥：

- 只有一个 `button#get-started` 且没有 `#agree`：转为 `yalovyWelcome` 的 continue 消息，进入登录注册。
- 只有一个 `button#agree` 且没有 `#get-started`：转为 `yalovyCommunityRules` 的 acknowledge 消息，进入 A 包主页。
- 未知消息、缺失/重复/同时出现的标记、非按钮标记均忽略；不单凭字符串 enter 直接进入主页。

原 HTML 不改，不依赖网页标题或部署后的文件名。已有 ReactNativeWebView 保留；适配成功发送一次后不重复发送，离页即停用。原生继续验证主帧、当前 WebView 和来源，B 容器在测试模式下还要求当前页面可见且加载完成。

`isDebug=false` 不安装此适配，正式页面原来的结构化消息保持原样。这里的 Debug 仍指 `Environment.isDebug`，不是 Xcode 编译模式。

## 长连接与支付

断线刷新调用同一环境的新 Open，重新取得 `longtoken`；Ably 的固定协议及凭据内部结构不参与项目别名转换。

长连接订阅成功后，仍通过当前 B 的 `baseURL + openPath` 发送就绪通知（`roomPushMsgType=2`）。这是原 B 握手，不是旧启动分流。验单仍使用当前 B 的验单地址和交易/收据/订单字段。

商品 ID 由 B 下发，环境开关不替换商品 ID 或 Bundle ID。此前的 `zww_*` 临时商品覆盖已经删除。

## 持久化与保护范围

- Keychain 设备号跨环境保持同一个值，不删除、不重新生成。
- B 订单继续使用既有正式 / 测试独立缓存键；不迁移或清空待验单交易。
- 原 A 账户、内容、钱包、草稿、Amy 展示数据及 APNs 记录不改写。
- H5 临时注册资料、相机授权窗口及 UUID 展示身份继续由原实现管理，不写入环境配置。

## 验证

原生共用日志只维护 canonical 字段分类，测试 Header / 请求 / 响应别名自动从当前 `AnniversaryMemoir.Registration` 配置派生，日志保留原始键名。旧注册混淆别名不再单独兼容；未知文本仍默认隐藏。B / Ably 当前敏感字段、密码、设备号、凭据整对象及 URL 查询参数继续脱敏，错误关键词诊断保留。变更日志规则不改变请求、响应或 1.5 秒重试流程。

`Verification/RunEnvironmentChecks.sh` 使用真实原生源文件，在临时副本中分别编译 test / normal，模拟 HTTP；不改工作区开关、不请求后台、不创建生物识别会话、不购买商品。

另运行 `ApiChecks.cjs`、`OpenRetryChecks.cjs`、`ScriptChecks.cjs`、`LoadingChecks.cjs` 并编译完整 App。正式接口按现有 ProtocolChecks 验证原字节、错误、取消和 1.5 秒启动重试。测试接口验证路径/Header/字段、密码规则、第三方对象透传、环境缓存和日志脱敏。

`node Verification/TestEntryChecks.cjs /Users/linqian/Downloads/welcome.html /Users/linqian/Downloads/guide.html` 可直接运行两份附件的原按钮脚本验证消息适配；不带参数使用独立内置 fixture，不需要将附件打包进 App。

编译与模拟验证不等同于真实后台验收；真实活体会话和后端交付需在切换后由用户操作验证。

此前环境统一时的真机启动记录：测试 Open 使用 App ID `12211337`、实际版本 `1.2`，HTTP 200 / code 0。随后 Ably 换令牌返回 HTTP 401 / code `40104`，其含义是签名请求时间戳超出允许窗口；当时需后台提供有效的新凭据或校准签名服务时钟。客户端保留签名原值，不重写 timestamp/mac。该记录未验证 B 长连接就绪，本次项目整理未重测真实后台。
