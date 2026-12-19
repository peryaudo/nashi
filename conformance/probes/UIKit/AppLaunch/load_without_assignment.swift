// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class AppLaunchNoAssignmentController: UIViewController {
    var calls: [String] = []
    override func loadView() { calls.append("load") }
    override func viewDidLoad() { super.viewDidLoad(); calls.append("didLoad") }
}

@MainActor
func probe_UIKit_AppLaunch_load_without_assignment(_ r: Recorder) {
    let controller = AppLaunchNoAssignmentController()
    let result = controller.view
    r.record("present", result != nil)
    r.record("loaded", controller.isViewLoaded)
    r.record("calls", controller.calls)
}
