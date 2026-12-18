# XYZSpeechKit migration notes
- Branch: spm-ios18; product/target: XYZSpeechKit; no package resources or third-party package dependencies.
- 每次录音创建独立请求和 tap，权限与回调经 MainActor 交付，音频数据仍就地转发；录音停止后旧回调不会影响下一次录音。
- Validation host: M6-2 / Xcode 27.3 / Swift 6.4.4; evidence and limits: [SPM_SUPPORT.md](SPM_SUPPORT.md).
- No podspec or stable-release changes. Before tagging, close the applicable runtime and host integration checks in [todolist.md](todolist.md).
