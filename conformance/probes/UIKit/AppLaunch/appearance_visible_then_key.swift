// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class AppearanceAppearanceVisibleThenKey: UIViewController {
    var events: [String] = []
    var frames: [CGRect] = []
    var attached: [Bool] = []
    var parented: [Bool] = []
    var animatedValues: [Bool] = []
    override func loadView() {
        events.append("loadView")
        view = UIView(frame: CGRect(x: 2, y: 4, width: 25, height: 35))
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
func probe_UIKit_AppLaunch_appearance_visible_then_key(_ r: Recorder) {
    func rectValues(_ value: CGRect) -> [Double] {
        [Double(value.origin.x), Double(value.origin.y), Double(value.size.width), Double(value.size.height)]
    }
    let controller = AppearanceAppearanceVisibleThenKey()
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 140, height: 210))
    defer { window.isHidden = true; window.rootViewController = nil }
    window.rootViewController = controller
    r.record("afterAssignment", controller.events)
    window.isHidden = false
    r.record("afterShow", controller.events)
    ProbeRunLoop.run(until: { controller.events.contains("didAppear") }, timeout: 0.2)
    r.record("afterTurn", controller.events)
    r.record("frames", controller.frames.map(rectValues), as: .geometry)
    r.record("attached", controller.attached)
    r.record("parented", controller.parented)
    r.record("animated", controller.animatedValues)
    window.makeKey()
    ProbeRunLoop.turn(2)
    r.record("afterSecondCall", controller.events)
}
