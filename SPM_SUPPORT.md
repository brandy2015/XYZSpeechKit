# XYZSpeechKit Swift Package Manager support / 支持说明
- iOS/iPadOS 18+, Swift 6 language mode; Swift tools 6.2 (Xcode with Swift 6.2 or later).
- In Xcode, add the repository URL, pick the `main` branch and link `XYZSpeechKit`. Branch is a migration candidate, not a stable release.
- SwiftPM example / 清单示例:
  ```swift
  .package(url: "https://github.com/brandy2015/XYZSpeechKit.git", branch: "main")
  // Target dependencies:
  .product(name: "XYZSpeechKit", package: "XYZSpeechKit")
  // Source:
  import XYZSpeechKit
  ```
- No external SwiftPM dependency or package resource. Do not link the Pod and package in the same app. The original podspec is unchanged. Host apps keep ownership of permission strings and their privacy disclosures.
- Each recording owns a fresh request and tap. Permission and result delivery return to MainActor, while PCM stays in the audio callback. Stale results cannot stop a later session.
- 每次录音创建独立请求和 tap，权限与回调经 MainActor 交付，音频数据仍就地转发；录音停止后旧回调不会影响下一次录音。
- 宿主需要 NSMicrophoneUsageDescription、NSSpeechRecognitionUsageDescription，并按需管理 AVAudioSession。待测：首次授权、拒绝、重复录音、识别结束／失败及切后台。
- Verified on M6-2, Xcode 27.3 (27C47), Swift 6.4.4, iOS 27.3 SDK: Swift 6 consumer build for generic iOS Simulator at iOS 18.0 deployment target; Swift 5 source typecheck at iOS 13.0. This is not an iOS 18 runtime, physical device, full CocoaPods integration, or App Store archive test.
- CI: manual package build workflow supplied; no hosted CI result claimed.

## Distribution policy

Only SwiftPM on `main` is maintained. Prior CocoaPods releases and tags are unchanged; [pre-cutover source](https://github.com/brandy2015/XYZSpeechKit/tree/df182b267c4e954d26c4e87b09205f741a8148cc). No CocoaPods release is part of this cutover.
