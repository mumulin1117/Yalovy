# Yalovy H5 登录注册接入

## 范围与保护项

实现、适配 H5、验证文件全部位于 `Yalovy/yalovyui`。工程仅补充编译/资源引用，`Info.plist` 补充相机与照片用途文字。原 `dist 2` 目录、A 包业务 Swift、原业务 H5、媒体及加密包未改动。用户已有 `AnniversaryMemoir.swift` 配置改动保留。

欢迎页沿用用户提供的 HTML、CSS 和元素，无新增 Sample/Test 链接或 Demo 标识。注册、照片准备、资料暂存、页面交互及 A 本地展示会话交接均放在 H5；原生只负责 WebView、系统权限、有界网络传输、长连接和原有支付。

## AboutYalo 模块与原生精简

新增及迁移的 H5 文件集中在 `RegistrationWelcome/AboutYalo`：

- `yalovy-api.js`：五接口请求字段、业务参数校验、上传 multipart 和返回字段转换。
- `yalovy-native.js`：H5 fetch 传输包装、临时展示资料/验证编号、按 UUID 交接、SDK 元数据日志。
- `bootstrap.html/js`：启动 Open、服务器地址交接与失败重试。
- `status.html/js/css`：注册、远程页面和 A 会话交接共用的加载、错误、重试界面。
- `yalovy-journal-session.js`：原 A store 的展示会话交接、自动进入、退出/删除监听与旧登录路由拦截。

旧 `config/yalovy-native.js` 和 `config/yalovy-journal-session.js` 已迁走；index 只更新脚本引用，原欢迎元素、样式和编译模块除既有 isNewUser 路由分支调整外未变。

`YalovyRoutedPageController` 已合并到 Registration 容器并删除，工程引用同步移除。Host 的独立原生 progress 控制器、三处原生错误按钮布局、重复 onFailure、固定 route 参数和未使用 fallback 参数链已移除。六个 Swift 文件从 1141 行减少至五个 947 行，净减少 194 行；统计包含仍供支付/长连接使用的公共日志。

Native Service 只保留公共身份 Header、有界 HTTP、最低服务器目标地址验证和日志；完整协议转换由 H5 执行。本地 H5 无需依赖跨域预检即可通过受限传输桥发请求。启动 Open 已由 H5 调用；后台长连接凭据刷新仍由原生既有生命周期处理。

## 页面路由

1. SceneDelegate → CoatPortrait → 唯一 Host → `AboutYalo/bootstrap.html`。本地 H5 使用注入的持久化 device ID 上下文调用新 Open，直接交接 `h5Url`，不以 `isNewUser` 或旧 A/B 状态分流。
2. 服务器页面发送 `yalovyWelcome`：`{action:"continue",source:"yalovy-welcome",version:1}` 后，进入提供的 dist 登录注册首页 `#/`。
3. dist 登录、注册、取消均调用文档接口。登录页移除旧 `isNewUser` 提示分支，直接交接合法的服务器 `h5Url`。无本地测试账号网络绕过，无伪造 H5 URL。
4. 服务器页面发送 `yalovyCommunityRules`：`{action:"acknowledge",source:"yalovy-community-rules",version:1}` 后，H5 会话适配进入原 A 首页。没有消息、未知消息、版本错误或非当前主文档的消息不触发页面切换。
5. 原 A `sign_out`、成功删除账号或业务 H5 `Close/logout` 返回新登录注册首页。退出不会再次请求启动接口而直接回到已验证的服务器页面。
6. 文档 Open 在启动、登录注册及后台连接刷新中，任何一次请求失败后等待 1.5 秒继续请求，直至返回完整有效结果，无总次数上限；用户离开、取消请求或停止后台任务时终止。每次请求独立超时，H5 的旧 20 秒总超时不截断整个重试过程。长连接不可用保留当前 H5，不自动切换 A 或登录页面。业务会话变更重新请求新 Open；启动不调用旧 `/app/open`，B 内部订阅确认保留原协议。

## 接口清单

身份：appId `39400055`，启用服务版本 `1.0.0`，域名 `https://yalovymuse.online`。App Store 展示版本独立。五接口始终使用同一设备号；公共身份 Header、JSON 与 multipart 字段使用文档别名，不能混交原名。

- Open：`POST /snuggle8/sweet/playtime`。
- Session：`POST /paw8/curious/buddy`，必须由用户明确同意，`consent=true`。
- Image：`POST /warmth7/snuggle/memory/corner/corner`，公共 Header + report ID，最多100张、每张不超过200KB。
- Result：`POST /naptime2/owner/snuggle/pet`，绑定照片、轮询和提交可选注册资料。
- Decline：`POST /playful7/feed/charm/training`，拒绝/取消使用对应原因，有会话时携带 verification ID。

Open 按文档不接受或验证密码；其 email 只控制测试邮箱路由。`code=0`、测试邮箱命中、`isNewUser=false` 或进入 A 展示页均不在客户端写成服务端 VERIFIED。原 dist 提供的密码字段不被错误地加到 Open。普通注册密码只在 Result 按协议传输。

Open 自动重试由 AboutYalo 的 requestOpen 统一处理 H5 请求；原生 sendOpen 仅处理没有可见 H5 的后台刷新。HTTP 错误、业务错误码、网络异常、超时、无效 JSON 或不完整结果都重试；成功要求 HTTP 2xx、code=0、非空 message、布尔 isNewUser 和合法 HTTPS h5Url，不按 isNewUser 选择页面。每次重试保留原参数及设备号，独立生成请求 UUID，并逐次打印原有脱敏日志。桥保留最近 4096 个 UUID 并额外校验进行中的请求，避免次数上限阻止长期重试。其余四接口保持原有请求策略。

longtoken 内部字段原样保留。有明确有效订阅能力时复用 B 原 WebView/Ably 消息/IAP 模块；空凭据仍加载同一个服务器 URL，不猜测通道。有效签名 TokenRequest 通过 Ably 官方接口兑换，不在客户端重签。新文档未提供支付接口，原支付验单保留。

2026-11-13 B 接入修正：直接复用项目已有 BirthdayKeepsake / MonthlyPlanner / SeasonalKeepsake 的 WebView、订阅、内购和回调；不新增控制器、事件兼容层或支付流程。移除了本次临时加入的额外诊断分支、错误路由和商品超时改动。

必要交接修正仅为：YalovyBusinessConnection 接受有效 HTTP 201 TokenDetails，并将已停用的 Ably v=1.2 改为 v=2（真机原返回 80024，[官方停用说明](https://ably.com/docs/platform/deprecate/protocol-v1)）；AnniversaryMemoir 当前测试配置的四个消息选择字段改为后台实际返回的 growthAlmanac，继续由原 GardenForaging.action 分发；PuppyPlayfulness 恢复参考项目原有的订阅就绪确认。该确认仅在原 action 11 回调中发送，启动和后台刷新仍调用新文档 Open。

原支付/退出/外链/消息转发、订单和验单处理不改写。真机已确认新 Open、TokenDetails 201、Ably action 4/10/11 和订阅确认 HTTP 200；已收到真实购买消息。最后收敛版是否出现苹果弹窗仍需实际点击验证，未确认真实购买。

## 启动加载与容器交接（2026-11-13）

当前版本采用下文“宠物陪跑与真实页面牵引”；此前的淡出和居中加载卡片为迭代记录。

新增产品运行资源仅在 AboutYalo：loading.js 共享表现逻辑，以及从原 LaunchImage 原样复制的 launch-background.png。bootstrap/status 共用 status.css；冷启动沿用原启动图，页面内 status 维持深色，不重复播放启动品牌。启动和普通 status 的加载指示器在 250ms 后出现；容器切换的 transition 模式立即显示。5 秒后给出慢连接提示，offline/online 只更新提示，不发请求、不改变重试。支持 Safe Area、减少动画及离开页面清理。

保留 RegistrationWelcome/index.html、assets、config 及原业务 H5。五接口、别名、业务消息协议和 1.5 秒 Open 重试均未修改；加载脚本不发业务请求，当前牵引动画仅通过已有 yalovyPage 发送本地绘制进度。

原生没有新增 Swift 文件或控制器。仅在现有 Host/Registration/Journal/B 控制器调整视图交接：旧控制器作为不可交互覆盖层保留，新 WebView 在下方真实加载；最终导航或原 A entered 后淡出旧层 220ms。open 不再中途替换一个 status WebView；启动 bootstrap 因而可连续覆盖 Open、凭据交换和目标首屏加载。首个 WebView 绘制前透出同一原启动图，避免系统启动图到本地 H5 之间的底色跳变。

就绪回调属于 Swift 容器内部，不新增 H5 消息。Registration 对齐当前 WKNavigation，忽略过期完成；remote 的中间 status 完成不会提前揭开。Journal 只在原 entered 或错误页可呈现后揭开，退休实例停止桥和超时；B 复用原有 WebView、长连接、内购、错误重试，成功和终态错误均可揭开。旧覆盖层停用输入、请求/相机或 B 连接，过期 generation 不得移除新覆盖层。使用真实旧视图，不创建用户内容截图。

首轮启动优化已验证 38 项加载表现、74 项 Open 重试、72 项 H5 API 和现有 ScriptChecks，及 42 项隔离 UIKit 容器交接检查。原 A WKWebView 仍为 Amy 760 Tokens、entered 后稳定主页、真实退出才 logout。该轮已在 iPhonex 安装和启动，Open HTTP 200、TokenDetails HTTP 201、Ably attached 和 B 订阅确认 HTTP 200 正常。WKNavigation 完成不代表第三方 SPA 所有异步内容加载完毕，本次未新增第三方 ready 协议。

### 登录与社区准则的加载反馈补充

首轮防闪屏保留了最上层旧页面，目标容器自身的 loading 也因此被遮住；同步创建 A 首页时，旧页面会像点击无响应。本轮在现有 status.html 增加 transition 模式：半透明遮罩、居中深色卡片和即时 Loading…，原欢迎页、登录页及远程社区准则的内容不变。

Host 只复用一个现有 Registration 容器实例呈现此 H5，首次需要时创建、切换结束后隐藏，后续重复使用；不新增 Swift 文件或控制器类型。非冷启动的服务器 URL 交接、欢迎按钮、准则按钮、退出及会话重试都先等待 H5 present() 两个渲染帧，再执行原业务流程；加载层一直保持顶层，目标最终导航、A entered 或原错误页就绪后一起淡出。切换起点更新原 generation 并取消旧路由任务，过期完成及重复操作不能关闭新 loading。冷启动仍直接使用原 bootstrap，不额外创建加载实例。

该轮通过 57 项加载检查、74 项 Open 重试、72 项 H5 API、ScriptChecks，以及 66 项真实 UIKit/WebKit 模拟器断言；后者确认指示器的实际 DOM 布局及两帧完成先于 token 请求和 journalFactory，并覆盖复用、防重入、错误恢复及旧回调。19 个受保护业务/API H5 文件 SHA-256 未变；签名 iOS 与模拟器 Debug 编译通过，两份 App 的 26 个 H5 资源均与源码一致。真实 macOS WKWebView 验证 320/375 宽 transition、离线提示和底层页面透出。该轮未安装真机，用户后续选择仅完成代码和编译验证。

### 宠物陪跑与真实页面牵引（当前）

使用用户确认的柯基绘制与动作，新增 AboutYalo/pet-runner.js，启动 bootstrap、普通 status、transition 统一为底部宠物 loading。启动和普通加载在 250ms 后一起显示小狗与 Loading…，切换时立即显示；原启动图不变。保留 5 秒慢网和离线提示；目标就绪开始拉页后停掉等待提示，避免读屏在转场中继续播报加载。原欢迎、登录、社区准则页面及业务资源未改。

真实目标页就绪后，小狗靠右 360ms、咬住绿色拉带 160ms、后仰拉紧 130ms、倒退牵引 850ms、轻缓落位 180ms。H5 负责狗、拉带、旧页区域遮罩和时间曲线；真实下一页仍是现有控制器的 UIView，由 Host 按相同进度从右侧移入，不使用页面截图、示意页面或新增原生控制器。冷启动在目的页就绪后将 bootstrap 的步态 phase 交给同一个透明加载实例，旧启动图仍在后方；后续登录成功、欢迎/准则按钮、退出及会话重试复用该实例。

只有精确本地 status 主文档的 transition 实例可发送 `{action:"transition",id,progress}`。Host 为本次就绪目标生成 UUID，校验 generation、当前控制器、UUID、数值类型/有限范围及单调性。输入与辅助功能保持禁用至动画结束，之后目标归位、移除旧页、隐藏并暂停加载层。旧消息与取消不得影响新页面；减少动态效果时直接落位。JS 缺失、进程终止或动画未结束由同一收尾处理恢复已就绪目标；4 秒兜底仅约束目标就绪后的视觉交接，不改变 Open 请求、重试或业务等待。

本轮通过 106 项 H5 加载/牵引检查、74 项 Open 重试、72 项 H5 API、完整 ScriptChecks 和 91 项真实 UIKit/WebKit 隔离模拟器断言。29 个受保护业务 H5/接口脚本及 A/B 原生文件 SHA-256 未变。签名 iOS 与模拟器 Debug 均编译通过，两份 App 的 27 个 H5 资源逐字节匹配源码。375×667、320×568 WKWebView 视觉检查通过；真实 UIKit 中途测量目标 view 左边缘与 H5 拉带边缘均为 188.111444，确认实际页面同步移动。按用户选择，本轮未安装真机，未调用真实认证或购买。详细证据见 RegistrationIntegration.json。

## 数据与会话

A 继续使用原解包入口路径、默认 WK 存储及原 Pinia store，确保原有内容、宠物、收藏、钱包与交易记录保留。旧 A 首次欢迎脚本只从运行时解包入口移除，不修改加密源包。旧 A 登录/注册不再作为产品入口；原退出、删除与业务 action 继续保留。

展示资料和 verification ID 在 H5 内存中暂存；成功终态有 H5 URL 后，用该 API 请求 UUID 绑定的 `handoff` 交接 email/nickname/birthday。收到规则页消息后，原生仅注入一次性 JSON `__YALOVY_PRESENTATION__`，由 A H5 自动进入社区并删除该全局；不向适配传密码或 token。Amy 复用现有 `account_demo_amy`、档案、余额和记录，不重建种子数据。普通新用户创建独立本地展示档案；没有资料且没有可恢复档案时建立中性的 Pet Keeper 展示上下文，不默认登录 Amy。该上下文不代表账号密码认证或生物认证。

恢复时优先原已登录账号，其次 H5 独立存储键 `yalovy.registration.account.v1` 的 account ID。该键不保存密码或验证状态；退出/成功删除时清理。原账号删除名单继续生效。

交接等待原路由初始化、主页导航和两帧渲染完成后才发送 entered。原 A splash 已排队的 900ms 旧登录跳转只拦截、不解释为退出；hash 回退也纠正到主页。只有原 sign_out 或成功删除账号才发送 logout。原生加载遮盖移除时同时隐藏原控制器的启动图，避免社区准则之后再次闪现旧启动页面。

## 桥接与权限

- `yalovyRegistration`：仅可信本地、可见的 index/bootstrap 主文档可发起五接口请求；支持 request/cancel/handoff/trace。request 发送 H5 已编码的完整请求体 base64、Content-Type 与可选 report ID，返回未转换的服务端别名 JSON。H5 负责 decode。原生限制端点、总大小、重定向及一次回执；handoff 必须匹配当前终态请求 UUID。
- `openUrl`：仅允许本轮服务器返回的合法 HTTPS URL；无本地 demo scheme。
- `yalovyWelcome` / `yalovyCommunityRules`：验证当前服务器 origin、主帧、同一 WebView 和完整 v1 消息；停止旧页面/连接后执行不同回调，重复消息不重复导航。
- `yalovyJournalSession`：仅原 A 解包主文档可发送 entered/failed/logout；原生不再调用独立的认证或 enter JavaScript 方法。H5 自动交接完成后发送 entered，原生移除加载遮盖。
- `yalovyPage`：只有精确的 `AboutYalo/status.html` 可发送 retry/back；transition 实例只接受绑定当前 UUID 的有限、单调 `progress`，用于实际目标页平移。状态页不能调用 API 或请求摄像头，远程页面不能驱动牵引进度。
- 摄像头只允许用户明确同意创建的有效会话、可信主文档、系统授权通过且页面仍可见时使用。关闭/取消会停止捕获并撤销本轮会话窗口。
- 保留原 dist UI。照片页的 Not now 调用 Decline；照片、视频和服务端凭据不持久化到会话适配。

## 日志

统一前缀 `[Yalovy API]`，通过请求 UUID 关联请求、HTTP 返回或异常。覆盖五接口、Ably 兑换、原支付验单及业务 WebSocket 连接/发送/返回/心跳。打印 URL 路由、method、状态及脱敏请求/响应结构；密码、个人资料、设备/push ID、照片、token、验单数据和签名均脱敏，未知字段默认不输出原值。H5 SDK 的其他 fetch 仅记录脱敏地址、method、status 和长度元数据，不读取/复制 SDK 请求或响应正文。SDK 内部二进制 WebSocket 不包装，避免改变实时视频传输。

## 验证

验证程序：

```sh
swiftc Yalovy/yalovyui/YalovyRegistrationService.swift Yalovy/yalovyui/Verification/ProtocolChecks.swift -o /tmp/yalovy-protocol-checks
/tmp/yalovy-protocol-checks
node Yalovy/yalovyui/Verification/ApiChecks.cjs
node Yalovy/yalovyui/Verification/OpenRetryChecks.cjs
node Yalovy/yalovyui/Verification/ScriptChecks.cjs
```

Swift 的 142 项 URLProtocol/传输检查验证公共 Header、请求字节原样转发、端点/类型/大小/取消边界、原始响应及日志脱敏；H5 API 的 72 项检查验证五接口字段别名、显式同意、图片边界、完整 multipart 字节和响应解码。H5 检查验证欢迎元素未变、没有本地账号绕过、API 身份交接、原业务数组/测试档案保留、恢复、退出及成功/失败删除语义。原业务数据通过只读 SnapshotAStore.py 比较摘要。

900ms 竞态回归直接执行原 core 的 splash mounted 回调；修复前能复现 entered 后误发 logout，修复后保持主页。完整原 A 资源在真实 macOS WKWebView 离线运行 2.3 秒后仍为主页且仅发送 entered；Amy 的 760 Tokens、资料和业务计数不变，原 sign_out 才发送一次 logout。iPhone 15 Pro 的修复版运行已捕获 journal.entered，实际使用体验及真机退出结果以用户后续测试为准。

未采集真人照片或视频，未创建真实 AWS 活体会话，未执行真实 App Store 支付。编译/fixture/Open 检查不等于真实活体链路认证成功。最终执行证据见 RegistrationIntegration.json。
