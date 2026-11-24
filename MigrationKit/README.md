# Yalovy 1.2 接入复用包

把这次 1.1 → 1.2 的成果拆成「通用接入流程、每项目配置、H5 品牌资源、目标 A 面适配」四部分。下一次用目标项目自己的接口文档、注册 dist、设计资源和词库，按同一流程接入。此包不修改当前 Yalovy 的运行代码，不自动发布网页。

新配置和原生参考源码都使用明文字符串；不依赖原来的字符串还原方法。H5 资源 PNG 封装与字符串处理分开，源 HTML/JS/JSON 保留可读版本。打包工具只在电脑上离线运行，不加入 App target 或构建阶段。

`Resources/reference/registrationPortrait.png` 同时保留 Yalovy 已有的成品参考，已与 `H5/reference/RegistrationWelcome` 逐文件还原比对。新项目调整品牌、dist 和配置后重新制作自己的成品。

## 从这里开始

1. 复制 [project.template.json](config/project.template.json) 为新项目的 profile，填写目标项目自己的值。[yalovy.reference.json](config/yalovy.reference.json) 仅用于理解字段，生成器会拒绝把它直接作为新项目配置。
2. 对照 [配置说明](docs/配置说明.md) 准备品牌资源、接口文档、兼容的注册 dist、原 A 面入口和词库。原生接入代码仍集中放在目标项目 `yalovyui`，新增 H5 在 `RegistrationWelcome/AboutYalo`。
3. 在本目录执行下面的命令，生成独立待接入目录。输出目录必须不存在，生成器不会覆盖当前 App。

```sh
python3 scripts/create_project.py \
  --config /absolute/path/NewApp.profile.json \
  --dist /absolute/path/NewApp-dist \
  --output /absolute/path/NewApp-integration \
  --validate-only

python3 scripts/create_project.py \
  --config /absolute/path/NewApp.profile.json \
  --dist /absolute/path/NewApp-dist \
  --output /absolute/path/NewApp-integration
```

工具需要 macOS、Xcode 命令行工具和 Python 3；离线检查还会使用 Node.js。没有新增运行时依赖，也没有 Ably SDK。生成过程不请求后台、不安装 App、不操作苹果订单。

## 生成的结果

- `yalovyui/*.swift`：16 份明文原生参考源，集中生成 `AnniversaryMemoir` 配置，保留原有容器、WebView、长连接与支付状态机。文件保留参考命名，目标词库重命名放在功能接通后进行。
- `yalovyui/RegistrationWelcome/`：保留输入 dist 的业务模块和资产，加入 AboutYalo 品牌覆盖、bootstrap/status、底部宠物奔跑与拉页动画、欢迎／社区规则模板及 A 会话适配脚本。
- `yalovyui/<archiveName>.png`：已完成加密封装，并用生成的实际解码器逐文件验证还原字节的静态资源。
- `integration-fragments/`：AppDelegate 合并示例和入口片段；不会创建第二个 AppDelegate、SceneDelegate 或原生主页。
- `project.profile.json`、`generation-manifest.json`、`INTEGRATION_REQUIRED.md`：明文配置、资源哈希和接入门槛。

只把接入后的 Swift、静态 PNG 和目标图片加入正确 App target。HTML 源目录、配置文档和外部打包工具保留在仓库中，不整体加入 App Bundle。欢迎／社区规则也可以从 AboutYalo 中单独部署，但本工具不会部署它们；后台仍需配置实际可访问的 H5 URL。

## 必须按项目处理的部分

品牌名字、配色、字体、图标、照片、启动图、欢迎页构图、社区规则和加载角色都应符合目标 App 内容。工具完成基础配置与接线，不能替代目标项目的独立设计。编译在 dist 里的品牌／法律文案需要由 H5 源工程重新构建，不能批量替换压缩脚本。

A 面会话是迁移边界：Yalovy 参考实现使用本地 H5 与 Vue/Pinia；其他框架或原生主页必须接到目标原有登录态、用户资料、退出和删除入口。只改 store ID 不足以完成适配。保留已发布 App 的数据与持久化键，不把参考邮箱、头像、初始代币当成新项目默认业务。

后台必须确认 B 动作／字段、商品归属、订阅就绪和验单合同。新的启动接口并不取代 B 就绪／验单接口。当前复用的是「本地持久化交易 → 后台验单成功 → 持久化确认 → finish 苹果交易」及约 30 秒前台静默补验；不在迁移时更换结算策略。

最后核对的 `build2` 提交已移除固定设备 ID 覆盖，本包同步使用可执行的 Keychain 路径。目标项目优先复用自己的已验证持久化设备 ID，升级时保持历史值，不复制历史测试覆盖。

## 执行与验收

- [迁移流程](docs/迁移流程.md)：按阶段接通，先业务再命名和清理。
- [原生接入边界](docs/原生接入边界.md)：生命周期、A 会话、资源和 B 复用位置。
- [H5 接入](docs/H5接入.md)：dist 品牌覆盖、页面消息、加载和全屏行为。
- [命名与交付](docs/命名与交付.md)：目标词库、Swift 文件大写、保持协议字符串、语法清理。
- [验收清单](docs/验收清单.md)：编译、离线、真机和后台分别记录证据。
- [复用提示词](docs/复用提示词.md)：下次把这份说明与目标项目材料交给 Codex。
- `contracts/`：从当前实际源码核对出的 API、路由、持久化、消息桥 JSON，作为对照，不能当作另一项目后台的默认配置。

完整离线自检：

```sh
python3 scripts/verify_kit.py
```

检查会使用另一套项目名称、浅色配色、域名和 B 字段离线生成，验证原生参考源的模拟器 Debug／Release 库编译及资源逐字节还原。已安装 Playwright 和 WebKit 时，设置 `PLAYWRIGHT_MODULE` 为包路径可加入浏览器交互检查；未配置时会明确显示该项跳过。

生成成功只证明候选产物、配置、资源和协议兼容性通过工具检查。目标 App 的 A 会话适配、工程接线、签名权限、完整编译以及相机／长连接／内购的真机联调仍按验收清单完成。
