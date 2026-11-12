# 原生接入

## 准备：替换接口域名

嵌入前，将交付包 `config/face-config.js` 中的 `baseUrl` 改为后台确认的正式 HTTPS 域名；接口路径按后台提供的配置填写。

## 第一步：嵌入并加载入口

将交付包完整放入 App 资源目录，保留 `index.html`、`assets/`、`config/` 的相对位置，使用一个 WebView 加载本地 `file://` 入口，无需本地 HTTP 服务。iOS 使用 `WKWebView.loadFileURL`，读取范围设为交付包目录。

```text
index.html?appId=项目ID&appVersion=应用版本&deviceId=稳定设备号#/
```

- `appId`、`appVersion`、`deviceId` 必传，使用后台认可的实际值；设备号重复打开保持一致。
- `pushToken` 可选，有值时追加 `&pushToken=推送Token`；所有参数值须 URL 编码，放在 `#` 前。
- `#/` 为欢迎页，`#/login` 可直接进入登录页。参数变化后重新加载。
- 全屏布局，关闭自动 contentInset，安全区由 H5 处理；iOS 关闭原生侧滑返回（`allowsBackForwardNavigationGestures=false`）。

## 第二步：对接 openUrl 桥接

加载前注册 `openUrl`，只对可信本地主文档开放。参数为一个 URL 字符串，原生收到后负责打开该链接。

| 容器                 | H5 调用方式                                               | 原生接收方式                                                         |
| -------------------- | --------------------------------------------------------- | -------------------------------------------------------------------- |
| Flutter InAppWebView | `window.flutter_inappwebview.callHandler('openUrl', url)` | 注册 `handlerName: 'openUrl'`，读取 `args[0]`，处理后立即返回 `null` |
| WKWebView            | `window.webkit.messageHandlers.openUrl.postMessage(url)`  | 注册名为 `openUrl` 的 handler，读取 `message.body as? String`        |

H5 优先使用 Flutter 通道。登录老用户及人脸成功、失败、取消的正常终态都会交接服务端返回的 `h5Url`；原生无需判断认证状态。不传 Token 对象，无额外回执协议；不要记录入口 URL 或返回链接。

## 第三步：配置权限

- 配置相机用途说明及系统权限：iOS 配置 `NSCameraUsageDescription`，其他平台配置对应相机权限；WebView 权限委托允许本页的摄像头请求。
- 支持系统选图，并按宿主使用的选图方式配置必要权限。
- iOS 开启 `allowsInlineMediaPlayback=true`，允许媒体播放无需额外手势。相机由用户点击采集提示的 Got it 后启动。
- 允许联网访问业务 API、AWS HTTPS／WebSocket 和模型 CDN。

## 第四步：替换协议与品牌样式

上线前按实际 App 更新以下内容，由 H5 开发方修改源码并重新打包交付：

- **隐私政策、服务条款**：`src/features/legal/content.ts`，替换示例正文，确认人脸照片、视频及认证供应商的数据处理说明；原生 App 的隐私政策与权限用途说明也需同步。
- **配色**：`src/styles/colors.less`；活体组件配色在 `src/features/face/runtime/theme.css`。
- **Logo**：`public/assets/common/registration-logo.png`。

原生真机确认：本地入口可加载、桥接可接收链接、选图及相机授权正常、返回或切后台后相机释放。
