// swift-tools-version: 6.2
import PackageDescription
let package = Package(name: "XYZSpeechKit", platforms: [.iOS(.v18)], products: [.library(name: "XYZSpeechKit", targets: ["XYZSpeechKit"])], targets: [.target(name: "XYZSpeechKit", path: "XYZSpeechKit/Classes", swiftSettings: [.defaultIsolation(MainActor.self)])], swiftLanguageModes: [.v6])
