// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class AppLaunchReentrantController: UIViewController {
    var calls = 0
    var nestedPresent = false
    override func loadView() {
        calls += 1
        if calls == 1 {
            nestedPresent = view != nil
        }
        view = UIView(frame: .zero)
    }
}

@MainActor
func probe_UIKit_AppLaunch_recursive_view_read(_ r: Recorder) {
    let controller = AppLaunchReentrantController()
    _ = controller.view
    r.record("calls", controller.calls)
    r.record("nestedPresent", controller.nestedPresent)
}
