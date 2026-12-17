import SwiftUI
import UIKit
import Combine
import MKKeyboard
import MKNavigation

@MainActor
public final class MKHostingController<Content: View>:
    UIHostingController<MKNavigationContent<Content>>,
    MKNavigationBarVisibilityProviding,
    MKSwipeBackProviding,
    MKKeyboardProviding
{
    private let navigation: MKNavigation

    public var pageConfiguration: MKPageConfiguration {
        didSet {
            guard pageConfiguration != oldValue else { return }
            refreshPageConfigurationIfVisible()
        }
    }

    public var navigationBarVisibility: MKNavigationBarVisibility {
        pageConfiguration.navigationBarVisibility
    }

    public var isSwipeBackEnabled: Bool {
        pageConfiguration.isSwipeBackEnabled
    }

    public var isEnableIQKeyboard: Bool {
        pageConfiguration.isEnableIQKeyboard
    }

    public var isEnableIQAutoToolbar: Bool {
        pageConfiguration.isEnableIQAutoToolbar
    }

    public var keyboardShouldResignOnTouchOutside: Bool {
        pageConfiguration.keyboardShouldResignOnTouchOutside
    }

    public init(rootView: Content, configuration: MKPageConfiguration = .init(), backgroundColor: UIColor = .systemBackground) {
        self.pageConfiguration = configuration
        self.navigation = MKNavigation()
        let content = MKNavigationContent(content: rootView, navigation: navigation)
        super.init(rootView: content)

        navigation.backgroundColor = backgroundColor
        navigation.viewController = self
    }

    @available(*, unavailable)
    public required init?(coder: NSCoder) {
        fatalError("请使用 init(rootView:)")
    }

    public override func viewDidLoad() {
        super.viewDidLoad()

        view.backgroundColor = navigation.backgroundColor
    }

    public override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        clearPageKeyboardConfiguration()
        restoreSwipeBackGestureOnExit()
    }

    public override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        applyPageKeyboardConfiguration()
        applySwipeBackPreferenceOnEntry()
    }

    public func updateContent(_ content: Content) {
        rootView = MKNavigationContent(content: content, navigation: navigation)
    }

    /// 用于已经显示的 HostingController 更新配置。
    private func refreshPageConfigurationIfVisible() {
        // 转场中的前后两页可能同时在 window 中，只有稳定显示的栈顶页可更新配置。
        guard viewIfLoaded?.window != nil else { return }
        if let navigationController {
            guard navigationController.topViewController === self,
                  navigationController.transitionCoordinator == nil else { return }
            (navigationController as? MKNavigationController)?.refreshPageConfiguration()
        }
        applyPageKeyboardConfiguration()
    }
}
