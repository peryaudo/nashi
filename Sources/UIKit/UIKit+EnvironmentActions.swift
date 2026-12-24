// SPDX-License-Identifier: Apache-2.0

// What SwiftUI's environment actions need of UIKit (docs/spec/SwiftUI/EnvironmentActions.md).

import Foundation
internal import NashiRuntime

extension UIViewController {
    var viewTraits: UITraitCollection {
        guard let view = viewIfLoaded else { nashiUnimplemented("UIViewController.traitCollection") }
        return view.traitCollection
    }
}

extension UIView {
    // The controller's override stands for a view without one of its own.
    var inheritedUserInterfaceStyle: UIUserInterfaceStyle {
        let controllerStyle = owningController?.overrideUserInterfaceStyle ?? .unspecified
        return controllerStyle != .unspecified ? controllerStyle : superview?.effectiveUserInterfaceStyle ?? DeviceAppearance.style
    }
}

extension UIApplication {
    func announceBackground() {
        if usesScenes, let scene = connectedScenes.first {
            NotificationCenter.default.post(name: UIScene.didEnterBackgroundNotification, object: scene)
        } else {
            delegate?.applicationDidEnterBackground?(self)
        }
    }

    // An app with scenes was still inactive 1 s after it left for Settings (Tests/LaunchResignApp)
    // and in the background within 3 s (Tests/ScenePhaseApp); no recording times it closer.
    func enterBackgroundAfterSettings() {
        settingsDepartures += 1
        let departure = settingsDepartures
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            MainActor.assumeIsolated {
                if departure == self.settingsDepartures && self.isAway { self.enterBackground() }
            }
        }
    }
}
