// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class AppLaunchReplacementController: UIViewController {
    var previous: UIView?
    var wasAttached: Bool?
    override func loadView() {
        wasAttached = previous?.window != nil
        view = UIView(frame: .zero)
    }
}

@MainActor
func probe_UIKit_AppLaunch_root_replacement_order(_ r: Recorder) {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 137, height: 189))
    let first = UIViewController()
    let second = AppLaunchReplacementController()
    defer { window.isHidden = true; window.rootViewController = nil }
    window.rootViewController = first
    window.makeKeyAndVisible()
    second.previous = first.view
    window.rootViewController = second
    r.record("previousAttachedDuringLoad", second.wasAttached)
    r.record("previousAttachedAfter", first.view.window === window)
    r.record("replacementLoaded", second.isViewLoaded)
}
