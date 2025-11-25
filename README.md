# mypdf-ui

Upload & convert PDF client demo.

## 使用说明

- 环境：安装 Flutter SDK（3.24+ 推荐）并连接目标设备或模拟器。
- 安装依赖：在项目根目录执行 `flutter pub get`。
- 本地运行：
  - 桌面/移动端：执行 `flutter run`，会在当前连接的设备上启动上传页面。
  - Web：执行 `flutter run -d chrome`，浏览器内会提示仅临时缓存，不会写入磁盘。
- 构建发布：根据平台选择 `flutter build apk`、`flutter build ios`、`flutter build windows`、`flutter build web` 等命令。

## 功能流程

- 点击上传卡片或按钮选择 PDF 文件（仅允许 .pdf）。
- 桌面/移动端会将文件复制到应用支持目录下的 `convert` 子目录，文件名附带时间戳（Windows 下目录位于应用支持路径的上一级 `mypdf-cilent/convert`）。
- Web 端目前只在内存中暂存选择结果，不会写入本地磁盘，并在界面上提示保存路径。
- 每次成功保存后，界面会显示原文件名和目标路径，未保存时会提示默认保存位置。
