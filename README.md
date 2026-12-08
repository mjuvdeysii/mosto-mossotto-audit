# 摸索台灯 Moss & Otto · 隐私、离线与临床参考公开审计仓库

[English](./README_EN.md) | 简体中文

本仓库是 **摸索台灯 Moss & Otto（磨石工坊 · Mosto Works 出品）** 的公开安全审计、零联网验证、隐私清单、临床参考文献目录与用户问题反馈仓库。

**摸索台灯 Moss & Otto** 是一款面向 0–3 岁育儿家庭的 **100% 本机离线运行** iOS 陪伴与照护记录应用。核心 SwiftUI / Metal 渲染引擎、原创插画资产与内容编排为闭源商业作品；为了让每一位父母与独立安全研究员都能**不依赖口头承诺、直接从编译产物与自动化审计证据验证隐私边界**，本仓库持续公开隐私清单原件、Mach-O 二进制离线核验脚本、CI 零外联抓包日志、43 项权威临床参考文献目录及无障碍/合规文档。

---

## 一、三大可验证技术承诺

1. **100% 物理级零外联（Zero Outbound Network）**：
   - 主应用（`Mossling.app`）与小组件扩展（`MosslingWidgetExtension.appex`）不链接 `AdSupport`、`AppTrackingTransparency`、`WebKit`、`SafariServices`、`Social` 或 `GameKit`；
   - 符号表零 `NSURLSession`、`NSURLConnection`、`nw_connection`、`CFSocket`、`_socket`、`_connect`、`SCNetworkReachability`；
   - 每次 Cloud CI 构建均在 iOS 环境中全程挂载系统网络日志探针，强断言 **0 次出站网络连接**（见 [`proofs/NET_LOG_PROOF.txt`](./proofs/NET_LOG_PROOF.txt)）。
2. **零追踪 · 零第三方 SDK · 仅本机加密沙盒与本机 App Group**：
   - 主应用与小组件隐私清单（[`privacy/App-PrivacyInfo.xcprivacy`](./privacy/App-PrivacyInfo.xcprivacy)、[`privacy/Widget-PrivacyInfo.xcprivacy`](./privacy/Widget-PrivacyInfo.xcprivacy)）均声明 `NSPrivacyTracking = false` 且 `NSPrivacyCollectedDataTypes = []`（零数据收集）；
   - `UIFileSharingEnabled = false`、`LSSupportsOpeningDocumentsInPlace = false`，且不申请 `NSPhotoLibraryUsageDescription`（使用系统进程外 `PhotosPicker`）；
   - 仅使用本机 App Group（`group.app.mossling`）在主应用、桌面小组件、灵动岛与锁屏控制中心之间进行本机进程间同步，零 iCloud/云端上传。
3. **原生 StoreKit 2 本机离线验签 · 零订阅**：
   - 核心照护记录、全历史日历、WHO 生长曲线、第一次文字、3D/2D 双画风、木琴、蔬菜食盒、当前月龄每日一玩与 JSON 本地备份永久免费；
   - 可选一次性买断 `app.mossling.pro.lifetime` 完全由 iOS 系统 `StoreKit 2` 在本机完成 JWS 签名校验，无自建业务服务器，无订阅。

---

## 二、如何自行验证 App Store / TestFlight 安装包？

在任意安装了 Xcode Command Line Tools（含 `otool`、`nm`、`codesign`、`PlistBuddy`）的 Mac 上，对解包后的 `.ipa` 或 `.app` 运行本仓库自带的 MIT 开源脚本：

```bash
bash verify_mossotto_ipa.sh /path/to/Mossling.ipa
```

脚本将输出主应用与小组件二进制的 `SHA-256` 摘要，并逐项检验动态库依赖、未定义外部符号表、签名权限（Entitlements）、`Info.plist` 合规项及双隐私清单：

- 最新发行版实测审计报告：[`proofs/AUDIT_REPORT.txt`](./proofs/AUDIT_REPORT.txt)
- 最新 CI 零联网探针日志：[`proofs/NET_LOG_PROOF.txt`](./proofs/NET_LOG_PROOF.txt)

---

## 三、仓库目录说明

| 路径 | 说明 |
| --- | --- |
| [`verify_mossotto_ipa.sh`](./verify_mossotto_ipa.sh) | 独立 Mach-O 二进制零联网、权限与隐私清单核验脚本（MIT 许可） |
| [`proofs/AUDIT_REPORT.txt`](./proofs/AUDIT_REPORT.txt) | 最新发行版构建、测试与隐私边界自动审计记录 |
| [`proofs/NET_LOG_PROOF.txt`](./proofs/NET_LOG_PROOF.txt) | Cloud CI 运行期间系统网络探针日志（断言 0 出站连接） |
| [`privacy/App-PrivacyInfo.xcprivacy`](./privacy/App-PrivacyInfo.xcprivacy) | 主应用提交 App Store 的官方隐私清单原件 |
| [`privacy/Widget-PrivacyInfo.xcprivacy`](./privacy/Widget-PrivacyInfo.xcprivacy) | 小组件与灵动岛扩展的官方隐私清单原件 |
| [`privacy/DATA_FLOW_ARCHITECTURE.md`](./privacy/DATA_FLOW_ARCHITECTURE.md) | 本机数据流、App Group 沙盒边界与离线交接二维码/锚点架构图 |
| [`clinical/CITATIONS.md`](./clinical/CITATIONS.md) | 全部 43 项权威临床参考文献目录（WHO 2006 / AAP / CDC / UK NHS / AU NIP / 中国国家卫健委） |
| [`compliance/`](./compliance/) | 隐私政策、使用条款、医学免责声明与 App Store 无障碍营养标签（中英双语） |
| [`licenses/`](./licenses/) | 本仓库 MIT 许可及内置开源字体 OFL 许可全文 |

---

## 四、问题反馈与联系

欢迎在本仓库的 **GitHub Issues** 提交问题反馈、医学参考勘误、无障碍建议或导入导出问题（**请勿在 Issue 中附带宝宝照片、真实姓名或完整出生日期**），或通过官方渠道联系：

- 官方网站：[https://mostoworks.com/mossotto.html](https://mostoworks.com/mossotto.html)
- 隐私政策：[https://mostoworks.com/privacy.html](https://mostoworks.com/privacy.html)
- 技术支持：`support@mostoworks.com`
