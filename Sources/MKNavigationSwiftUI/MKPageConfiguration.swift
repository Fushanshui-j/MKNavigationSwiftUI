import MKNavigation

/// UIKit 页面和 SwiftUI 页面共用的控制器配置。
public struct MKPageConfiguration: Equatable {
    public var navigationBarVisibility: MKNavigationBarVisibility = .visible
    public var isSwipeBackEnabled = true
    public var isEnableIQKeyboard = false
    public var isEnableIQAutoToolbar = false
    public var keyboardShouldResignOnTouchOutside = true

    public init(
        navigationBarVisibility: MKNavigationBarVisibility = .visible,
        isSwipeBackEnabled: Bool = true,
        isEnableIQKeyboard: Bool = false,
        isEnableIQAutoToolbar: Bool = false,
        keyboardShouldResignOnTouchOutside: Bool = true
    ) {
        self.navigationBarVisibility = navigationBarVisibility
        self.isSwipeBackEnabled = isSwipeBackEnabled
        self.isEnableIQKeyboard = isEnableIQKeyboard
        self.isEnableIQAutoToolbar = isEnableIQAutoToolbar
        self.keyboardShouldResignOnTouchOutside = keyboardShouldResignOnTouchOutside
    }
}
