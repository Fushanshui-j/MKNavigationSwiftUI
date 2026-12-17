// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "MKNavigationSwiftUI",
    platforms: [.iOS(.v16)],
    products: [.library(name: "MKNavigationSwiftUI", targets: ["MKNavigationSwiftUI"])],
    dependencies: [
        .package(url: "https://github.com/Fushanshui-j/MKNavigation.git", branch: "master"),
        .package(url: "https://github.com/Fushanshui-j/MKKeyboard.git", branch: "master")
    ],
    targets: [
        .target(name: "MKNavigationSwiftUI", dependencies: [
            .product(name: "MKNavigation", package: "MKNavigation"),
            .product(name: "MKKeyboard", package: "MKKeyboard")
        ])
    ]
)
