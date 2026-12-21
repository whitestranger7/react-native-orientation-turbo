// swift-tools-version: 5.9
import PackageDescription

// RN 0.89 resolves this manifest through build/generated/autolinking/libs/OrientationTurbo.
// The host supplies the React Native binaries and generated TurboModule spec.
let package = Package(
  name: "OrientationTurbo",
  platforms: [.iOS("15.1")],
  products: [
    .library(name: "OrientationTurbo", targets: ["OrientationTurboBridge"])
  ],
  dependencies: [
    .package(name: "OrientationTurboCore", path: "Native"),
    .package(name: "ReactNative", path: "../../../../xcframeworks"),
    .package(name: "React-GeneratedCode", path: "../../../ios")
  ],
  targets: [
    .target(
      name: "OrientationTurboBridge",
      dependencies: [
        .product(name: "OrientationTurboCore", package: "OrientationTurboCore"),
        .product(name: "ReactHeaders", package: "ReactNative"),
        .product(name: "ReactNativeHeaders", package: "ReactNative"),
        .product(name: "ReactNativeDependenciesHeaders", package: "ReactNative"),
        .product(name: "ReactAppHeaders", package: "React-GeneratedCode")
      ],
      path: "Bridge",
      publicHeadersPath: "include",
      cxxSettings: [
        .define("RCT_NEW_ARCH_ENABLED", to: "1"),
        .define("DEBUG", .when(configuration: .debug)),
        .define("NDEBUG", .when(configuration: .release))
      ]
    )
  ],
  cxxLanguageStandard: .cxx20
)
