// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class AppLaunchInitTrackingController: UIViewController {
    var calls = 0
    override init(nibName: String?, bundle: Bundle?) {
        super.init(nibName: nibName, bundle: bundle)
        calls += 1
    }
    required init?(coder: NSCoder) { super.init(coder: coder) }
}

@MainActor
func probe_UIKit_AppLaunch_controller_initializers(_ r: Recorder) {
    let first = AppLaunchInitTrackingController()
    let second = AppLaunchInitTrackingController(nibName: nil, bundle: nil)
    r.record("initCalls", [first.calls, second.calls])
    r.record("initialLoaded", [first.isViewLoaded, second.isViewLoaded])
    r.record("frames", [first.view.frame, second.view.frame], as: .geometry)
}
