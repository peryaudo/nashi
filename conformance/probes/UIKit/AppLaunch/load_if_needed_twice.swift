// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class LifecycleLoadIfNeededTwice: UIViewController {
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
        view = UIView(frame: CGRect(x: 3, y: 5, width: 40, height: 70))
        observe("afterAssignment")
    }
    override func viewDidLoad() {
        super.viewDidLoad()
        observe("didLoad")
    }
}

@MainActor
func probe_UIKit_AppLaunch_load_if_needed_twice(_ r: Recorder) {
    let controller = LifecycleLoadIfNeededTwice()
    r.record("initialLoaded", controller.isViewLoaded)
    r.record("initialPresent", controller.viewIfLoaded != nil)
    r.record("initialEvents", controller.events)
    controller.loadViewIfNeeded()
    r.record("firstEvents", controller.events)
    controller.loadViewIfNeeded()
    r.record("events", controller.events)
    r.record("loaded", controller.loaded)
    r.record("present", controller.present)
    r.record("finalLoaded", controller.isViewLoaded)
    r.record("finalPresent", controller.viewIfLoaded != nil)
}
