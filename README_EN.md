# Moss & Otto (摸索台灯) · Public Privacy, Offline & Clinical Audit Repository

English | [简体中文](./README.md)

This repository is the public transparency, zero-network verification, privacy manifest, clinical citations, and issue-tracking hub for **Moss & Otto (摸索台灯)** by **Mosto Works (磨石工坊)**.

**Moss & Otto** is a **100% on-device, offline-first** iOS parenting & infant care companion for families with children aged 0–36 months. While the SwiftUI/Metal engine, original illustrations, and curated guide prose are proprietary commercial IP, parents and independent security researchers should never have to take privacy promises on faith. This repository publishes the exact Apple Privacy Manifests, a standalone Mach-O binary verifier, Cloud CI zero-network probe logs, all 43 authoritative clinical citations, and accessibility/legal compliance documents.

---

## 1. Three Verifiable Technical Guarantees

1. **100% Zero Outbound Network Traffic**:
   - Neither `Mossling.app` nor `MosslingWidgetExtension.appex` links `AdSupport`, `AppTrackingTransparency`, `WebKit`, `SafariServices`, `Social`, or `GameKit`.
   - Zero imported symbols for `NSURLSession`, `NSURLConnection`, `nw_connection`, `CFSocket`, `_socket`, `_connect`, or `SCNetworkReachability`.
   - Every Cloud CI test run attaches an OS-level network log stream probe and hard-asserts **0 outbound connections** (see [`proofs/NET_LOG_PROOF.txt`](./proofs/NET_LOG_PROOF.txt)).
2. **Zero Tracking · Zero Third-Party SDKs · Local Sandbox Only**:
   - Both [`privacy/App-PrivacyInfo.xcprivacy`](./privacy/App-PrivacyInfo.xcprivacy) and [`privacy/Widget-PrivacyInfo.xcprivacy`](./privacy/Widget-PrivacyInfo.xcprivacy) declare `NSPrivacyTracking = false` and `NSPrivacyCollectedDataTypes = []`.
   - `UIFileSharingEnabled = false`, `LSSupportsOpeningDocumentsInPlace = false`, and zero `NSPhotoLibraryUsageDescription` (out-of-process `PhotosPicker` only).
   - Uses a single local App Group (`group.app.mossling`) strictly for on-device IPC between the main app, Home/Lock Screen widgets, Live Activities, and Control Center — zero iCloud or remote servers.
3. **Native On-Device StoreKit 2 Verification · Zero Subscriptions**:
   - Core care logging, full history calendar, WHO growth curves, text Firsts, 3D/2D art styles, Xylophone, Vegetable First Foods drawer, current-month daily play, and JSON local backups are free forever.
   - The optional one-time lifetime purchase (`app.mossling.pro.lifetime`, Family Sharing enabled) is verified locally via iOS `StoreKit 2` JWS signatures with zero backend servers.

---

## 2. Independently Verify Any App Store / TestFlight Build

On any Mac with Xcode Command Line Tools (`otool`, `nm`, `codesign`, `PlistBuddy`), run the MIT-licensed verifier against any `.ipa` or `.app` bundle:

```bash
bash verify_mossotto_ipa.sh /path/to/Mossling.ipa
```

- Latest build & verification report: [`proofs/AUDIT_REPORT.txt`](./proofs/AUDIT_REPORT.txt)
- Latest CI zero-network probe output: [`proofs/NET_LOG_PROOF.txt`](./proofs/NET_LOG_PROOF.txt)

---

## 3. Repository Structure

| Path | Purpose |
| --- | --- |
| [`verify_mossotto_ipa.sh`](./verify_mossotto_ipa.sh) | Standalone Mach-O binary, entitlement, `Info.plist`, and privacy manifest verifier (MIT) |
| [`proofs/AUDIT_REPORT.txt`](./proofs/AUDIT_REPORT.txt) | Latest release build, test suite, and privacy boundary audit summary |
| [`proofs/NET_LOG_PROOF.txt`](./proofs/NET_LOG_PROOF.txt) | Cloud CI OS-level network probe output asserting 0 outbound connections |
| [`privacy/App-PrivacyInfo.xcprivacy`](./privacy/App-PrivacyInfo.xcprivacy) | Main app Apple Privacy Manifest submitted to App Store Connect |
| [`privacy/Widget-PrivacyInfo.xcprivacy`](./privacy/Widget-PrivacyInfo.xcprivacy) | Widget & Live Activity extension Apple Privacy Manifest |
| [`privacy/DATA_FLOW_ARCHITECTURE.md`](./privacy/DATA_FLOW_ARCHITECTURE.md) | On-device data-flow, App Group boundary & `#`-fragment Handover QR architecture |
| [`clinical/CITATIONS.md`](./clinical/CITATIONS.md) | All 43 authoritative clinical references (WHO 2006, AAP, CDC, UK NHS, AU NIP, China NHC) |
| [`compliance/`](./compliance/) | Privacy Policy, Terms of Use, Medical Disclaimer & Accessibility Nutrition Labels (ZH/EN) |
| [`licenses/`](./licenses/) | MIT license for audit scripts and OFL font licenses |

---

## 4. Feedback & Support

Please use **GitHub Issues** in this repository for bug reports, clinical citation errata, accessibility feedback, or backup/import questions (**never attach child photos, full names, or exact birthdates**), or reach us at:

- Website: [https://mostoworks.com/mossotto.html](https://mostoworks.com/mossotto.html)
- Privacy Policy: [https://mostoworks.com/privacy.html](https://mostoworks.com/privacy.html)
- Support Email: `support@mostoworks.com`
