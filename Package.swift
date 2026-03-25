// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "NukeThumbnailOrientationRepro",
    defaultLocalization: "en",
    platforms: [.iOS(.v17)],
    products: [
        .library(
            name: "NukeThumbnailOrientationRepro",
            targets: ["NukeThumbnailOrientationRepro"]
        )
    ],
    dependencies: [
        .package(url: "https://github.com/kean/Nuke.git", exact: "13.0.0")
    ],
    targets: [
        .target(
            name: "NukeThumbnailOrientationRepro",
            dependencies: [
                .product(name: "Nuke", package: "Nuke"),
                .product(name: "NukeUI", package: "Nuke")
            ]
        )
    ]
)
