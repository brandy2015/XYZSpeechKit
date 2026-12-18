# XYZSpeechKit remaining release checks
- [ ] 宿主需要 NSMicrophoneUsageDescription、NSSpeechRecognitionUsageDescription，并按需管理 AVAudioSession。待测：首次授权、拒绝、重复录音、识别结束／失败及切后台。
- [ ] Exercise a host CocoaPods integration and an SPM host archive.
- [ ] Review host privacy disclosures against actual permission/data paths.
- [ ] Run the manual hosted CI workflow; record the selected Xcode version and result.
- [ ] Review public API and versioning before tagging or merging to stable.
