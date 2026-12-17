import SwiftUI
import UIKit
import Combine
import MKKeyboard
import MKNavigation

@MainActor
public final class MKNavigation: ObservableObject {

    var backgroundColor: UIColor = .systemBackground
    weak var viewController: UIViewController?

    private var activeController: UINavigationController? {
        guard let page = viewController,
              page.viewIfLoaded?.window != nil,
              let controller = page.navigationController,
              controller.topViewController === page,
              controller.transitionCoordinator == nil else {
            return nil
        }

        return controller
    }

    public func push<Destination: View>(
        _ destination: Destination,
        animated: Bool = true,
        configuration: MKPageConfiguration = .init()
    ) {
        guard let controller = activeController else { return }

        let destinationController = MKHostingController(
            rootView: destination,
            configuration: configuration,
            backgroundColor: backgroundColor
        )

        controller.pushViewController(
            destinationController,
            animated: animated
        )
    }

    public func pop(animated: Bool = true) {
        guard let controller = activeController else { return }

        controller.popViewController(animated: animated)
    }
}
