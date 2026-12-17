import SwiftUI
import MKNavigationSwiftUI

struct MKHome: View {
    var body: some View {
        MKNavigationPushLink(configuration: .init(isEnableIQKeyboard: true)) {
            MKDetail()
        } label: {
            Text("打开详情")
        }
    }
}

struct MKDetail: View {
    @EnvironmentObject private var navigation: MKNavigation
    var body: some View {
        Button("返回") { navigation.pop() }
    }
}

struct MKExample: View {
    var body: some View {
        MKNavigationPreview { MKHome() }
    }
}
