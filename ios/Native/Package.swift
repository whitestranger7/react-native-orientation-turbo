// swift-tools-version: 5.9
import PackageDescription

// The native API and its tests have no React Native dependencies.
let package = Package(
  name: "OrientationTurboCore",
  platforms: [.iOS("15.1")],
  products: [
    .library(name: "OrientationTurboCore", targets: ["OrientationTurbo"])
  ],
  targets: [
    .target(name: "OrientationTurbo"),
    .testTarget(name: "OrientationTurboTests", dependencies: ["OrientationTurbo"], path: "Tests")
  ]
)
