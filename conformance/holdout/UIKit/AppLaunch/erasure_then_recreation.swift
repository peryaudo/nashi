// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class LifecycleErasureThenRecreation: UIViewController {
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
        view = UIView(frame: CGRect(x: 4, y: 2, width: 81, height: 63))
        observe("afterAssignment")
    }
    override func viewDidLoad() {
        super.viewDidLoad()
        observe("didLoad")
    }
}

@MainActor
func probe_UIKit_AppLaunch_erasure_then_recreation(_ r: Recorder) {
    let controller = LifecycleErasureThenRecreation()
    r.record("initialLoaded", controller.isViewLoaded)
    r.record("initialPresent", controller.viewIfLoaded != nil)
    r.record("initialEvents", controller.events)
    let first = controller.view!
    controller.view = nil
    r.record("afterClear", controller.isViewLoaded)
    r.record("eventsAfterClear", controller.events)
    let second = controller.view
    r.record("same", first === second)
    r.record("events", controller.events)
    r.record("loaded", controller.loaded)
    r.record("present", controller.present)
    r.record("finalLoaded", controller.isViewLoaded)
    r.record("finalPresent", controller.viewIfLoaded != nil)
}
