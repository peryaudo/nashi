// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class VisibilityAppearanceHideInIsAppearing: UIViewController {
    var events: [String] = []
    var interrupt: (() -> Void)?

    override func loadView() {
        events.append("loadView")
        view = UIView(frame: .zero)
    }
    override func viewDidLoad() {
        super.viewDidLoad()
        events.append("didLoad")
    }
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        events.append("willAppear")
    }
    override func viewIsAppearing(_ animated: Bool) {
        super.viewIsAppearing(animated)
        events.append("isAppearing")
        if let action = interrupt {
            interrupt = nil
            action()
        }
    }
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        events.append("didAppear")
    }
    override func viewWillLayoutSubviews() {
        super.viewWillLayoutSubviews()
        events.append("willLayout")
    }
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        events.append("didLayout")
    }
}

@MainActor
func probe_UIKit_AppLaunch_appearance_hide_in_is_appearing(_ r: Recorder) {
    let window = UIWindow(frame: CGRect(x: 3, y: 7, width: 143, height: 207))
    let controller = VisibilityAppearanceHideInIsAppearing()
    defer {
        controller.interrupt = nil
        window.isHidden = true
        window.rootViewController = nil
    }
    func observe(_ phase: String) {
        r.record(phase + "Events", controller.events)
        r.record(phase + "State", [window.isHidden, window.isKeyWindow, controller.isViewLoaded,
                                   controller.viewIfLoaded?.window === window,
                                   controller.viewIfLoaded?.superview != nil])
        r.record(phase + "Children", window.subviews.count)
    }
    window.rootViewController = controller
    controller.interrupt = {
        controller.events.append("hide")
        window.isHidden = true
    }
    window.makeKeyAndVisible()
    observe("firstReturn")
    ProbeRunLoop.run(for: 0.08)
    observe("interrupted")
    controller.interrupt = nil
    let loadedView = controller.viewIfLoaded
    controller.events.append("showAgain")
    window.makeKeyAndVisible()
    observe("secondReturn")
    ProbeRunLoop.run(for: 0.12)
    observe("shownAgain")
    r.record("sameView", loadedView != nil && controller.viewIfLoaded === loadedView)
    r.snapshot("finalHierarchy", window, size: window.bounds.size)
}
