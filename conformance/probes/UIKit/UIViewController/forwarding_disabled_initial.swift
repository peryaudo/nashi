// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
private final class Container: UIViewController {
    override var shouldAutomaticallyForwardAppearanceMethods: Bool { false }
}

@MainActor
private final class Child: UIViewController {
    var events: [String] = []

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        events.append("willAppear")
    }

    override func viewIsAppearing(_ animated: Bool) {
        super.viewIsAppearing(animated)
        events.append("isAppearing")
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        events.append("didAppear")
    }
}

@MainActor
func probe_UIKit_UIViewController_forwarding_disabled_initial(_ r: Recorder) {
    let parent = Container()
    let child = Child()
    parent.addChild(child)
    child.view.frame = CGRect(x: 10, y: 90, width: 120, height: 150)
    parent.view.addSubview(child.view)
    child.didMove(toParent: parent)

    let window = UIWindow(frame: UIScreen.main.bounds)
    defer { window.isHidden = true; window.rootViewController = nil }
    window.rootViewController = parent
    window.makeKeyAndVisible()
    ProbeRunLoop.run(for: 0.06)
    r.record("automatic", child.events)

    child.beginAppearanceTransition(true, animated: false)
    child.endAppearanceTransition()
    r.record("manual", child.events)
}
