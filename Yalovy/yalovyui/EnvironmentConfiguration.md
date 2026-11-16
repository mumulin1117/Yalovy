# 正式环境配置

项目仅保留正式服务，不再提供运行环境切换开关。Xcode 的 Debug / Release 只决定编译与调试方式，二者使用完全相同的正式接口与消息协议。

## 配置入口

`AnniversaryMemoir.swift` 的 `Registration`、`Environment`、`API`、`Bridge`、`Callback` 集中管理正式配置。迁移新项目时按现有 `#warning` 标记核对域名、App ID、服务版本及 B 字段；不要只替换单个支付字段。

- 登录注册：`https://yalovymuse.online`，App ID `39400055`，版本自动读取项目的 `CFBundleShortVersionString`（Xcode 的 App Version）。
- 五个接口：`/client/face-verification/open`、`user-status`、`session`、`result`、`decline`，全部 POST。
- B 服务：`https://yalo.zuid600r.link`。
- 订阅就绪通知：`/yalovy/houette/start`，不是 App 启动分流接口。
- 内购验单：`/yalovy/houette/check`，按当前协议以空 JSON 对象 `{}` 确认成功。

登录注册使用原始 Header（appId/appVersion/deviceNo）与 JSON 字节，不再执行测试字段转换。H5 的本地 AboutYalo 适配仅接受 `registrationEnvironment: "normal"`，普通浏览器继续读取 `config/face-config.js`。已交付的注册编译模块与 AWS 运行时不修改。

## B 消息与支付

接收动作字段为 `growthAlmanac`，购买/退出/外跳/转发动作分别为 `coatSoftness`、`fitnessBaseline`、`assimilationRate`、`Wellbeing`。商品 ID、网页订单号、外跳地址字段分别为 `nutrientMatrix`、`growthTrajectory`、`coatSheen`。

请求中的 deviceID/appVersion/pushToken/acknowledgment/transactionID/receipt/orderID，分别对应 `markerFluency`、`lengthMeasure`、`circumferenceGauge`、`inhibitionPractice`、`colorSaturation`、`silhouetteFraming`、`callbackResult`。支付结果继续通过 `payResult` 及原回传字段发送，商品 ID 直接使用后台下发值。

正式欢迎页使用 `yalovyWelcome`，正文 `{ action: "continue", source: "yalovy-welcome", version: 1 }`。社区准则使用 `yalovyCommunityRules`，正文 `{ action: "acknowledge", source: "yalovy-community-rules", version: 1 }`。

## 持久化与日志

设备 ID 继续读取原 Keychain 服务、账户及 suffix，不重新生成。正式订单继续使用 `yalovy.b.purchases`，原子文件写入、历史导入、启动恢复、前台约 30 秒静默补单和订单防重保持原实现。此次清理不删除真机订单或苹果交易队列。

接口请求、响应和内购商品 ID 日志继续保留，沿用原敏感字段脱敏。已删除仅供调试使用的启动耗时、A 会话流程输出和旧实时测试入口。

## 验证

`Verification/RunEnvironmentChecks.sh` 直接编译正式配置并使用离线 HTTP 替身，检查五接口、原始字节、持久化键、取消重试及日志隐私；不生成测试环境版本。其余离线支付、加载、会话和桥回归检查继续保留，不参与 App 打包，也不会发起真实支付。
