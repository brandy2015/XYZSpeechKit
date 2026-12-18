# XYZSpeechKit

## 当前维护方式 / Maintained distribution

 只维护 Swift Package Manager。Xcode → Add Package Dependencies，使用 `https://github.com/brandy2015/XYZSpeechKit.git`，选择 **Branch: `main`**，链接 `XYZSpeechKit`。最低 iOS/iPadOS 18，使用 Swift 6 语言模式。现有应用应提交 `Package.resolved`，并移除同一产品及共有依赖的 CocoaPods 链接，避免重复链接。

 SwiftPM is the only maintained distribution. Add the URL above using the `main` branch and select `XYZSpeechKit`. Existing CocoaPods releases and tags remain available but receive no new updates. Any CocoaPods instructions below are historical only. [Historical source](https://github.com/brandy2015/XYZSpeechKit/tree/df182b267c4e954d26c4e87b09205f741a8148cc) · [SwiftPM details](SPM_SUPPORT.md).

 [![License MIT](https://img.shields.io/badge/license-MIT-green.svg?style=flat)](https://github.com/cywd/FitRefresh/blob/master/LICENSE) 


# XYZSpeechKit
Swift调用苹果语音库

 

## Requirements
* Xcode 12.3 or higher
* iOS 13.0 or higher (may work on previous versions, just did not test it)
* ARC

Swift 5.3

## Swift Package Manager / SPM

iOS/iPadOS 18+ · Swift 6 · Swift tools 6.2. Xcode「Add Package Dependencies」输入 `https://github.com/brandy2015/XYZSpeechKit.git`，选 `main` 分支，添加 `XYZSpeechKit`，代码中使用 `import XYZSpeechKit`。不要同时链接 CocoaPods 的同名模块。详细说明见 [SPM_SUPPORT.md](SPM_SUPPORT.md)。
