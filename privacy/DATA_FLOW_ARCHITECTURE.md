# Moss & Otto — On-Device Data Flow & Privacy Architecture

**Moss & Otto (摸索台灯)** is engineered as a strictly **zero-server, on-device** iOS application. No developer-operated backend, analytics collector, crash reporter, ad SDK, or cloud sync service exists anywhere in the runtime path.

## 1. System Data-Flow Diagram

```mermaid
flowchart TD
    subgraph Device["iPhone Sandbox (100% On-Device)"]
        App["Mossling.app\n(SwiftUI + Metal + Local Audio)"]
        Store["Local JSON & Media Storage\n(Application Support + App Group)"]
        Group["Local App Group IPC\ngroup.app.mossling"]
        Widget["MosslingWidgetExtension.appex\n(Home/Lock Widgets, Live Activity, Control Center)"]
        Photos["Out-of-Process PhotosPicker\n(Zero Full Photo Library Read)"]
        SK2["Apple StoreKit 2\n(On-Device JWS Entitlement Verification)"]
        Export["User-Initiated Exports\n(JSON / Markdown / CSV / Yearbook PDF / Clinic PDF / Offline QR)"]
    end

    subgraph External["External (Only When Explicitly Triggered by User)"]
        AppStore["Apple App Store / StoreKit\n(Optional One-Time IAP Only)"]
        StaticPage["Static Handover Web Page\nmostoworks.com/handover.html#base64url\n(Fragment Never Sent to Server)"]
    end

    App <--> Store
    App <--> Group
    Group <--> Widget
    Photos -->|"Selected Photo Only"| App
    App <--> SK2
    SK2 -.->|"User Taps Purchase / Restore"| AppStore
    App -->|"User Taps Share / Export"| Export
    Export -.->|"User Shares Link or QR with Trusted Family"| StaticPage
```

## 2. Explicit Privacy & Security Boundaries

| Boundary | Implementation | Verification Method |
| --- | --- | --- |
| **Network Isolation** | Zero `URLSession`, `Network.framework`, `CFNetwork`, or raw BSD sockets in app & widget binaries. | `verify_mossotto_ipa.sh` (`otool -L`, `nm -u`) + CI `NET_LOG_PROOF.txt` (`0` outbound connections). |
| **App Group Scope** | `group.app.mossling` is used exclusively on-device so Home Screen widgets, Live Activities, and Control Center buttons reflect and append local care logs without opening the full app. | `codesign -d --entitlements :-` |
| **File Exposure** | `UIFileSharingEnabled = false` and `LSSupportsOpeningDocumentsInPlace = false`; backups and PDFs are shared strictly via iOS system Share Sheet. | `Info.plist` check in `verify_mossotto_ipa.sh` & CI pre-upload gate. |
| **Photo Privacy** | Uses system out-of-process `PhotosPicker`; `NSPhotoLibraryUsageDescription` is absent from `Info.plist`. `NSPhotoLibraryAddUsageDescription` is requested only if the user explicitly saves a keepsake image. | `Info.plist` check in `verify_mossotto_ipa.sh`. |
| **Offline Handover QR & `#` Fragment** | Handover Beacon & Family Card encode care summaries as client-side `base64url` after the `#` URL fragment (RFC 3986 fragments are never transmitted in HTTP requests) and render QR codes offline via CoreImage `CIQRCodeGenerator`. Sensitive medical notes are redacted by default. | Static inspection of `mostoworks.com/handover.html` & CI unit tests (`CraftDelightTests`). |
| **Monetization** | Single optional non-consumable lifetime purchase (`app.mossling.pro.lifetime`, Family Sharing enabled, zero subscriptions), verified on-device via StoreKit 2 JWS. | `PrivacyInfo.xcprivacy` (`NSPrivacyCollectedDataTypes = []`). |
