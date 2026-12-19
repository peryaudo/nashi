// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class OrderedPresentationMoments: UIViewController {
    var events: [String] = []
    var frames: [CGRect] = []
    var attached: [Bool] = []
    var parented: [Bool] = []
    var animatedValues: [Bool] = []
    override func loadView() {
        events.append("loadView")
        view = UIView(frame: CGRect(x: 11, y: 3, width: 32, height: 17))
    }
    override func viewDidLoad() { events.append("viewDidLoad"); super.viewDidLoad() }
    private func observe(_ event: String) {
        events.append(event)
        frames.append(view.frame)
        attached.append(view.window != nil)
        parented.append(view.superview != nil)
    }
    override func viewWillAppear(_ animated: Bool) { super.viewWillAppear(animated); animatedValues.append(animated); observe("willAppear") }
    override func viewIsAppearing(_ animated: Bool) { super.viewIsAppearing(animated); animatedValues.append(animated); observe("isAppearing") }
    override func viewDidAppear(_ animated: Bool) { super.viewDidAppear(animated); animatedValues.append(animated); observe("didAppear") }
    override func viewWillLayoutSubviews() { super.viewWillLayoutSubviews(); observe("willLayout") }
    override func viewDidLayoutSubviews() { super.viewDidLayoutSubviews(); observe("didLayout") }
}

@MainActor
func probe_UIKit_AppLaunch_ordered_presentation_moments(_ r: Recorder) {
    func rectValues(_ value: CGRect) -> [Double] {
        [Double(value.origin.x), Double(value.origin.y), Double(value.size.width), Double(value.size.height)]
    }
    let controller = OrderedPresentationMoments()
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 95, height: 185))
    defer { window.isHidden = true; window.rootViewController = nil }
    window.rootViewController = controller
    r.record("afterAssignment", controller.events)
    window.makeKeyAndVisible()
    r.record("afterShow", controller.events)
    ProbeRunLoop.run(until: { controller.events.contains("didAppear") }, timeout: 0.5)
    r.record("afterTurn", controller.events)
    let frames = controller.frames.map(rectValues)
    // A failed appearance transition can leave the callback log empty.
    // Geometry records require at least one numeric component.
    if frames.isEmpty {
        r.record("frames", frames)
    } else {
        r.record("frames", frames, as: .geometry)
    }
    r.record("attached", controller.attached)
    r.record("parented", controller.parented)
    r.record("animated", controller.animatedValues)
}
