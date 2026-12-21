# 构建简体中文安装包

R2 的主程序沿用 `594ffe4` 的 v1.25 汉化代码。请使用 x64 Release 构建。安装脚本为 [Setup.zh-CN.iss](Setup.zh-CN.iss)，使用 Inno Setup 6.7.4 编译。原版安装脚本保持不变。

## 准备文件

在仓库根目录的 `build/zh-CN/` 下放置以下文件。发布的二进制文件只作为 Release 附件提供。

| 文件 | 来源 |
| --- | --- |
| `SteamlessController.exe` | 本分支的 Release 构建，文件版本 1.25 |
| `SteamlessDeviceCycle.exe`、`ViGEmBusProbe.exe` | [上游 v1.25 安装包](https://github.com/ddeverill/SteamlessController/releases/tag/v1.25) 内的原文件，也可根据 README 编译这两个目标 |
| `ViGEmBus_1.22.0_x64_x86_arm64.exe` | 同一安装包中的 [ViGEmBus 1.22.0](https://github.com/nefarius/ViGEmBus/releases/tag/v1.22.0)，保留 Nefarius 数字签名 |
| `msvcp140.dll`、`vcruntime140.dll`、`vcruntime140_1.dll` | Visual C++ 2022 x64 可再发行组件 Microsoft.VC143.CRT 14.44.35112 |
| `MicrosoftEdgeWebview2Setup.exe` | [微软 Evergreen 引导程序](https://go.microsoft.com/fwlink/p/?LinkId=2124703)，校验 Microsoft Corporation 签名。[部署文档](https://learn.microsoft.com/microsoft-edge/webview2/concepts/distribution) |
| `ChineseSimplified.isl` | [Inno Setup 6.7.4 简体中文社区翻译](https://github.com/jrsoftware/issrc/blob/is-6_7_4/Files/Languages/Unofficial/ChineseSimplified.isl) |
| `guide.txt` | 仓库根目录的 [使用说明.txt](../使用说明.txt)，转为 UTF-8 BOM、CRLF |

在同级的 `licenses/` 子目录内放入项目 MIT 许可、ViGEmClient.cpp 开头的 MIT 许可、[ViGEmBus 许可](https://github.com/nefarius/ViGEmBus/blob/v1.22.0/LICENSE)、WebView2 SDK 1.0.2849.39 的 LICENSE 和 NOTICE、Inno Setup 的 license.txt。各文件使用不同的 .txt 文件名。

## 打包与验证

从仓库根目录执行 `ISCC.exe resources\Setup.zh-CN.iss`。输出目录为 `build/zh-CN-output/`。

R2 使用的上游 v1.25 安装包 SHA-256 为 `3de8ab95cd260a7bff69046f27d361ce0e4ce2008caaeff85a8155a1e3d1980e`。发布前解包核对应用、助手和检测工具是否同目录，确认驱动、WebView2 引导程序、运行库、说明和许可证均已包含。请勿打包本机的设置、注册表导出或日志。
