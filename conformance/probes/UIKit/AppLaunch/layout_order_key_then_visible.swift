// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class ContentLayoutOrderKeyThenVisible: UIView {
    var observe: ((String) -> Void)?

    override func willMove(toSuperview newSuperview: UIView?) {
        super.willMove(toSuperview: newSuperview)
        observe?(newSuperview == nil ? "willDetach" : "willAttach")
    }

    override func didMoveToSuperview() {
        super.didMoveToSuperview()
        observe?(superview == nil ? "didDetach" : "didAttach")
    }
}

private final class ControllerLayoutOrderKeyThenVisible: UIViewController {
    let content = ContentLayoutOrderKeyThenVisible(frame: .zero)
    var observe: ((String) -> Void)?

    override func loadView() {
        view = content
        observe?("loadView")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        observe?("didLoad")
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        observe?("willAppear")
    }

    override func viewIsAppearing(_ animated: Bool) {
        super.viewIsAppearing(animated)
        observe?("isAppearing")
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        observe?("didAppear")
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        observe?("willDisappear")
    }

    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        observe?("didDisappear")
    }

    override func viewWillLayoutSubviews() {
        super.viewWillLayoutSubviews()
        observe?("willLayout")
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        observe?("didLayout")
    }
}

@MainActor
func probe_UIKit_AppLaunch_layout_order_key_then_visible(_ r: Recorder) {
    // `earlier` is created before `later` and shown after it.
    let earlier = UIWindow(frame: CGRect(x: 3, y: 7, width: 129, height: 181))
    let later = UIWindow(frame: CGRect(x: 13, y: 17, width: 143, height: 197))
    let earlierRoot = ControllerLayoutOrderKeyThenVisible()
    let laterRoot = ControllerLayoutOrderKeyThenVisible()
    let controllers = [earlierRoot, laterRoot]
    var events: [String] = []
    earlierRoot.observe = { events.append("earlier." + $0) }
    laterRoot.observe = { events.append("later." + $0) }
    defer {
        for controller in controllers { controller.observe = nil }
        earlier.isHidden = true
        later.isHidden = true
        earlier.rootViewController = nil
        later.rootViewController = nil
    }

    earlier.rootViewController = earlierRoot
    later.rootViewController = laterRoot
    later.makeKeyAndVisible()
    earlier.isHidden = false
    r.record("returnedEvents", events)
    r.record("returnedKey", [earlier.isKeyWindow, later.isKeyWindow])
    ProbeRunLoop.run(for: 0.15)
    r.record("settledEvents", events)
    r.record("settledKey", [earlier.isKeyWindow, later.isKeyWindow])
}
