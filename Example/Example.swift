import MKNavigationSwiftUI
import UIKit
import SwiftUI

@main
final class MKAppDelegate: UIResponder, UIApplicationDelegate {
    func application(_ application: UIApplication,
                     configurationForConnecting session: UISceneSession,
                     options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        let configuration = UISceneConfiguration(name: nil, sessionRole: session.role)
        configuration.delegateClass = MKSceneDelegate.self
        return configuration
    }
}

final class MKSceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession,
               options connectionOptions: UIScene.ConnectionOptions) {
        guard let scene = scene as? UIWindowScene else { return }
        let window = UIWindow(windowScene: scene)
        window.rootViewController = UIHostingController(rootView: MKExample().ignoresSafeArea())
        window.tintColor = .systemIndigo
        window.makeKeyAndVisible()
        self.window = window
    }
}

// MARK: - MKNavigationSwiftUI 使用示例

struct MKExample: View {
    var body: some View {
        MKNavigationPreview { MKHome() }
    }
}

struct MKHome: View {
    @EnvironmentObject private var navigation: MKNavigation
    @State private var name = ""
    var body: some View {
        Form {
            Section { Text("选择访客预览，或填写昵称后打开自己的名片。").foregroundStyle(.secondary) }
            Section("直接跳转") {
                MKNavigationPushLink(configuration: .init(isEnableIQKeyboard: true)) {
                    MKDetail(name: "访客")
                } label: {
                    Label("以访客身份查看", systemImage: "person.crop.circle")
                }
            }
            Section("校验后跳转") {
                TextField("请输入昵称", text: $name)
                Button("查看我的名片") {
                    navigation.push(MKDetail(name: name), configuration: .init(isSwipeBackEnabled: false))
                }
                .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        }
        .navigationTitle("名片预览")
    }
}

struct MKDetail: View {
    let name: String
    @EnvironmentObject private var navigation: MKNavigation
    var body: some View {
        VStack(spacing: 24) {
            Image(systemName: "person.crop.circle.fill").font(.system(size: 72)).foregroundStyle(.indigo)
            Text(name).font(.title.bold())
            Button("返回编辑") { navigation.pop() }.buttonStyle(.borderedProminent)
        }
        .navigationTitle("名片")
    }
}
