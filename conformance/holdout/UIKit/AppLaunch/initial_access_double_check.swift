// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class LifecycleInitialAccessDoubleCheck: UIViewController {
    var events: [String] = []
    var loaded: [Bool] = []
    var present: [Bool] = []
    private func observe(_ event: String) {
        events.append(event)
        loaded.append(isViewLoaded)
        present.append(viewIfLoaded != nil)
    }
    override func loadView() {
        observe("beforeAssignment")
        view = UIView(frame: CGRect(x: 12, y: 8, width: 110, height: 60))
        observe("afterAssignment")
    }
    override func viewDidLoad() {
        super.viewDidLoad()
        observe("didLoad")
    }
}

@MainActor
func probe_UIKit_AppLaunch_initial_access_double_check(_ r: Recorder) {
    let controller = LifecycleInitialAccessDoubleCheck()
    r.record("initialLoaded", controller.isViewLoaded)
    r.record("initialPresent", controller.viewIfLoaded != nil)
    r.record("initialEvents", controller.events)
    let first = controller.view
    let second = controller.view
    r.record("same", first === second)
    r.record("events", controller.events)
    r.record("loaded", controller.loaded)
    r.record("present", controller.present)
    r.record("finalLoaded", controller.isViewLoaded)
    r.record("finalPresent", controller.viewIfLoaded != nil)
}
