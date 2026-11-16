# 新项目接入与维护

这套接入继续使用现有 H5 业务、WebView 容器和消息桥。项目配置集中修改，业务流程不需要在 Swift 和 H5 中各实现一遍。

## 定位迁移标记

全局搜索 `#warning` 或 `【新项目接入】`。Swift 标记会显示在 Xcode 编译警告中；H5 的 JavaScript/CSS 使用注释标记，不产生运行时日志或界面元素。

标记覆盖正式环境、登录注册与 B 后台协议、持久化、品牌资源、工程能力、A 控制器/资源入口、H5 项目常量、store/旧路由和正式网页按钮消息。仅在迁移时按提示核对；当前配置与业务行为保持不变。通用桥协议、可信来源校验、Ably/StoreKit 状态机及加载生命周期继续复用。

## 配置入口

- `AnniversaryMemoir.swift`：按用途分组的正式配置常量；登录注册接口、App ID、服务版本，以及 B 消息、订阅就绪通知、验单和回传配置。
- `RegistrationWelcome/AboutYalo/yalovy-project.js`：A 页面根节点、Pinia store ID、主页路径、展示账户缓存键、已有示例账户邮箱及默认展示资料。当前值保持原 Yalovy 行为。
- `RegistrationWelcome/assets/yalovy-theme.css`：现有注册主题；`AboutYalo/status.css` 与同名图片资源管理加载页外观。替换新项目品牌资源时保留引用路径。
- `CoatPortrait.swift`：现有 App 的入口适配和 `journalEntry()` 资源准备；`SceneDelegate` 原有闭包提供 A 控制器。目标项目在这些位置连接自己的主页资源与控制器。

`seedAccountEmail` 只用于保护已有示例档案，不能用它创建账户、认证登录或绕过后台流程。初始展示值也不代表支付、服务器余额或授权结果。

## 可复用部分

`YalovyRegistrationService` 保留五个接口的原生原字节传输、返回地址校验、取消、重定向限制及没有可见注册页时的 Open 刷新。其前半部分的 `YalovyAPITrace` 是全项目共用日志，B 长连接、订阅和验单也会调用。

`YalovyRegistrationContext` 同时提供 H5 上下文、有序入口 Query 和 canonical Header。Query 使用 `deviceId`，HTTP 使用 `deviceNo`；可选 pushToken 不进入身份 Header。新项目继续通过这一处身份生成逻辑接入。

`YalovyRegistrationResources.freshWebViewConfiguration()` 每次创建独立配置，只共享原有播放选项。注册页继续使用非持久 WebView，B 页面继续使用默认数据存储；各自的桥、手势、来源校验和生命周期保留在原容器内。

加密注册资源在后台准备，先显示原有启动图，再加载原有 H5。首次还原后保存资源包与各文件的 SHA-256；后续启动校验一致即可复用，资源包更新、文件缺失或内容损坏时重新解密还原。像素复制复用系统 vImage 批量转换；无需资源生成工具或新增 H5，原 A 仍沿用原来的资源准备入口。

App 内 bootstrap 使用透明背景，连续保留原启动图，首次及后续页面交接均保留原宠物牵引动画（系统开启减少动态效果时直接交接）。远程欢迎/社区准则容器禁用外层滚动和回弹。B WebView 在 `didCommit` 开始呈现时交接，后续资源继续加载；原 `didFinish` 仍负责业务消息就绪、排队回传和完成超时取消，错误重试入口保留。

`YalovyEntryHostController` 管理页面交接，统一 loading 后进入登录页或 A 主页的动作。`YalovyJournalSessionController` 注入配置和 A 会话适配；项目专属的 A 资源查找及旧入口脚本处理集中在 `CoatPortrait.journalEntry()`。

H5 的启动重试、注册表单、活体运行时、结果轮询、错误 UI、宠物加载及牵引动画继续使用当前实现。`yalovy-project.js` 在原有同一个 documentEnd 注入脚本内、会话适配代码之前同步执行，无新增网页请求或消息桥。

## 迁移顺序

1. 将已生成的 `registrationPortrait.png` 加入 Copy Bundle Resources，携带现有 `YearlyGrowthMosaic.swift` 及当前接入依赖。App 直接加载并解密还原此 PNG，不需要资源生成工具或构建脚本。`RegistrationWelcome` 源文件仅供维护，不加入 App 资源；后续修改 H5 时需同步更新 PNG。仅拷贝两个 Registration Swift 文件不足以包含资源、B 长连接、支付、推送、设备号和加载能力。
2. 在 `AnniversaryMemoir` 填写目标项目的正式登录注册与 B 接口及字段，核对 App ID、版本规则、B 消息、订阅就绪通知和验单配置。原生环境上下文仍是 App 内唯一 API 配置来源。
3. 连接目标项目主页控制器及 A 资源入口，按目标 store 核对 `yalovy-project.js`。如果 store 的字段、方法或框架发生变化，需要适配 `yalovy-journal-session.js`，不能只更换 store ID。
4. 核对主题、同名资源、Xcode Bundle ID、相机/麦克风权限、签名、推送及真实内购商品配置。设备号继续通过目标 App 的 Keychain 实现，迁移现有 App 时不修改旧持久化键。
5. 保留 request/cancel/handoff/trace v2、欢迎/准则 v1、B 原消息及 UUID/来源校验。完整编译后按下面的回归范围验证。

新项目主题和接口发生变化时另行修改；本次整理没有改变这些内容，也没有重建交付的编译模块。

## 内购与静默补单

`SeasonalKeepsake` 复用现有 StoreKit 支付、收据和 `PuppyPlayfulness.confirm` 验单链路。业务订单、商品、苹果交易号和收据快照保存在 Application Support 的 `YalovyPurchases/<purchaseRecordsKey>.json`，采用原子写入；继续使用正式历史缓存键 `yalovy.b.purchases`。仅在该文件不存在时导入旧 UserDefaults；文件损坏或不可写时停止新付款，不能用空队列覆盖历史记录。

后台确认成功后先持久化 confirmed，再结束对应苹果交易，遵循 [Apple 先交付再完成交易的要求](https://developer.apple.com/documentation/storekit/finishing-a-transaction)。已确认或取消的订单保留轻量终态用于防重，已确认订单移出待补单并清除收据。已归属、待验单的旧订单不占前台购买锁；无法归属的交易仍保留，不按商品猜测业务订单。

App 启动及回到前台会恢复订单；运行于前台时，失败订单约 30 秒后重试。补单使用原交易号、已保存的凭据和原业务订单，只调用原验单接口；不会重新付款，也不会静默刷新 Apple 收据或显示原生 loading/提示。正常购买的 loading 等到首次验单结束，成功不显示原生提示，用户取消会提示且不进入补单。Apple 在 20 秒内未返回本次支付结果时，结束界面等待并回传 pending，继续保留原交易请求，不能把超时视为取消或支付失败；稍后的交易回调继续处理，用户迟到的取消仍显示提示。

迁移必须确认后台按苹果交易号、业务订单及其原账号幂等入账，并对重复请求返回原成功结果；客户端防重不能替代后台幂等。后台历史结果仍只投递原通道；当前会话明确重发同一订单时，会在当前通道收到 pending 或取消/失败终态，避免网页一直等待，但不会把旧账号已验证成功的权益发给新会话，也不改变原订单归属。Apple 仍可能对未完成交易重投或限制新购，客户端解除等待不能保证绕过平台限制；可靠验单和交付是最终完成条件。

## 验证

在项目根目录执行：

```sh
bash Yalovy/yalovyui/Verification/RunRegistrationArchiveChecks.sh
bash Yalovy/yalovyui/Verification/RunEnvironmentChecks.sh
bash Yalovy/yalovyui/Verification/RunStorePurchaseChecks.sh
node Yalovy/yalovyui/Verification/ApiChecks.cjs
node Yalovy/yalovyui/Verification/OpenRetryChecks.cjs
node Yalovy/yalovyui/Verification/ScriptChecks.cjs
node Yalovy/yalovyui/Verification/LoadingChecks.cjs
```

环境检查在临时副本编译唯一正式配置，不请求后台。ScriptChecks 验证原 Amy 档案、业务数据、账户恢复/退出/删除、旧 splash 防护，并用另一组项目配置验证迁移入口。

StorePurchaseChecks 编译实际内购源码，以离线框架/后台替身验证原子持久化、旧数据迁移、重启补单、按订单防重、首次验单等待、静默定时重试和交易完成顺序，不会发起真实购买。

资源检查使用实际解包器，逐文件比较已生成 PNG 与 RegistrationWelcome 源文件，并检查原 A 资源、缓存复用、跨启动文件校验、缺失/损坏缓存恢复及必需入口，不生成或修改源资源。

另完成 Debug/Release 编译，核对 App 只携带 `registrationPortrait.png`，运行时还原后包含 `AboutYalo/yalovy-project.js`。真机验收覆盖冷启动及弱网重试、登录/注册/活体、欢迎与准则按钮、进入 A 主页、退出、B 长连接、内购取消/结果回传和待验单恢复；编译与离线检查不能替代这些后台及设备验收。

详细协议见 `RegistrationIntegration.md`，环境说明见 `EnvironmentConfiguration.md`，接入清单和验证记录见 `RegistrationIntegration.json`。
