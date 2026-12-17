import SwiftUI
import UIKit
import Combine
import MKKeyboard
import MKNavigation

public struct MKNavigationContent<Content: View>: View {

    let content: Content
    let navigation: MKNavigation

    public var body: some View {
        content.environmentObject(navigation)
    }
}
