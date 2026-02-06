// swift-tools-version: 5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
  name: "FileStorageKit",
  platforms: [
    .iOS(.v15),
    .macOS(.v12),
  ],
  products: [
    .library(
      name: "FileStorageKit",
      targets: ["FileStorageKit"]
    )
  ],
  targets: [
    .target(
      name: "FileStorageKit",
      path: "Sources"
    ),
    .testTarget(
      name: "FileStorageKitTests",
      dependencies: ["FileStorageKit"]
    ),
  ]
)
