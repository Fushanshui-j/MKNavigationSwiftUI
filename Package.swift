// swift-tools-version: 6.2
import PackageDescription
import Foundation

// 本地联调显式启用。发布的仓库和 SwiftPM 的远端检出默认使用 GitHub。
private let packageRoot = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
private let useLocalPackages = FileManager.default.fileExists(
    atPath: packageRoot.appendingPathComponent(".use-local-packages").path
)

private func sharedPackage(_ name: String) -> Package.Dependency {
    if useLocalPackages {
        return .package(path: "../\(name)")
    }
    return .package(url: "https://github.com/Fushanshui-j/\(name).git", branch: "master")
}

let package = Package(
    name: "MKNavigationSwiftUI",
    platforms: [.iOS(.v16)],
    products: [.library(name: "MKNavigationSwiftUI", targets: ["MKNavigationSwiftUI"])],
    dependencies: [
        sharedPackage("MKNavigation"),
        sharedPackage("MKKeyboard")
    ],
    targets: [
        .target(name: "MKNavigationSwiftUI", dependencies: [
            .product(name: "MKNavigation", package: "MKNavigation"),
            .product(name: "MKKeyboard", package: "MKKeyboard")
        ])
    ]
)
