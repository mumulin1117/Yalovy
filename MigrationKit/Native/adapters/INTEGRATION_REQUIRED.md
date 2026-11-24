# 接入前必须完成

此目录是独立接入候选产物，不会修改或自动接入目标工程。

1. 对照 MigrationKit/docs/原生接入边界.md 合并 AppDelegate/Scene 生命周期。不要复制第二个 AppDelegate。
2. 将 yalovyui 中需要复用的 Swift 和生成的 PNG 加入目标；已有相同功能时优先接入目标实现，避免第二套 WebView/StoreKit 队列。RegistrationWelcome 源目录保留在仓库，不加入 Copy Bundle Resources。
3. 核对 A 主界面创建、CoatPortrait A 资源入口、YalovyplumeIodineQuinoa 和 AboutYalo/yalovy-journal-session.js。原生 A 主界面必须提供目标会话 adapter；不能冒用 Pinia schema。
4. 核对启动图、B fallback 图片和目标资源解码器。若 A 资源复用此解码器，密钥及格式必须兼容原 A 资源。已有解码器应复用，避免重定义。
5. 审阅 H5 主题、图标、欢迎/规则的实际业务内容和目标词库命名。技术桥名称可以保持共享协议名称。
6. 后台确认消息字段、StoreKit 商品归属和验单幂等后，跑完整验收清单并做真机冷启动/购买取消/异常补单/退出测试。

生成成功不代表目标 App 已经编译、后台验单或真机验证通过。详细步骤见 MigrationKit/README.md。
