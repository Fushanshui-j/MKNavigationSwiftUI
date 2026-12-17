import MKNavigation
import SwiftUI
import UIKit

/// 在支持 iOS 16 的工程中，预览由 MKNavigationController 承载的 SwiftUI 页面。
public struct MKNavigationPreview<Content: View>: UIViewControllerRepresentable {
    private let content: Content
    private let configuration: MKPageConfiguration

    private let makeNavigation: (UIViewController) -> MKNavigationController
    private let backgroundColor: UIColor

    public init(
        backgroundColor: UIColor = .systemBackground,
        makeNavigation: @escaping (UIViewController) -> MKNavigationController = { MKNavigationController(rootViewController: $0) },
        configuration: MKPageConfiguration = .init(),
        @ViewBuilder content: () -> Content
    ) {
        self.makeNavigation = makeNavigation
        self.backgroundColor = backgroundColor
        self.configuration = configuration
        self.content = content()
    }

    public func makeUIViewController(context: Context) -> MKNavigationController {
        let hostingController = MKHostingController(
            rootView: content,
            configuration: configuration,
            backgroundColor: backgroundColor
        )
        return makeNavigation(hostingController)
    }

    public func updateUIViewController(_ navigationController: MKNavigationController, context: Context) {
        let hostingController = navigationController.viewControllers.first as? MKHostingController<Content>
        hostingController?.pageConfiguration = configuration
        hostingController?.updateContent(content)
    }
}
