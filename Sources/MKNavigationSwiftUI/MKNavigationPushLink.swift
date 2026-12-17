import SwiftUI
import UIKit
import Combine
import MKKeyboard
import MKNavigation

public struct MKNavigationPushLink<Destination: View, Label: View>: View {

    @EnvironmentObject private var navigation: MKNavigation

    private let destination: () -> Destination
    private let label: Label
    private let animated: Bool
    private let configuration: MKPageConfiguration

    public init(
        animated: Bool = true,
        configuration: MKPageConfiguration = .init(),
        @ViewBuilder destination: @escaping () -> Destination,
        @ViewBuilder label: () -> Label
    ) {
        self.animated = animated
        self.configuration = configuration
        self.destination = destination
        self.label = label()
    }

    public var body: some View {
        Button {
            navigation.push(
                destination(),
                animated: animated,
                configuration: configuration
            )
        } label: {
            label
        }
    }
}
