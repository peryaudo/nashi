// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class ContentRootOutsideReplaceHidden: UIView {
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

private final class ControllerRootOutsideReplaceHidden: UIViewController {
    let content = ContentRootOutsideReplaceHidden(frame: .zero)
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
func probe_UIKit_AppLaunch_root_outside_replace_hidden(_ r: Recorder) {
    let window = UIWindow(frame: CGRect(x: 7, y: 13, width: 137, height: 189))
    let original = ControllerRootOutsideReplaceHidden()
    let replacement = ControllerRootOutsideReplaceHidden()
    let controllers = [original, replacement]
    var events: [String] = []
    original.observe = { events.append("original." + $0) }
    original.content.observe = { events.append("original.content." + $0) }
    replacement.observe = { events.append("replacement." + $0) }
    replacement.content.observe = { events.append("replacement.content." + $0) }
    defer {
        for controller in controllers {
            controller.observe = nil
            controller.content.observe = nil
        }
        window.isHidden = true
        window.rootViewController = nil
    }

    func record(_ phase: String) {
        r.record(phase + "Events", events)
        r.record(phase + "Window", [window.isHidden, window.isKeyWindow,
                                    window.rootViewController === original,
                                    window.rootViewController === replacement])
        r.record(phase + "Views", controllers.map { controller in
            [controller.isViewLoaded, controller.content.superview != nil, controller.content.window === window]
        })
        r.record(phase + "Children", window.subviews.count)
    }

    window.rootViewController = original
    window.makeKeyAndVisible()
    ProbeRunLoop.run(for: 0.15)
    record("appeared")
    events.removeAll()
    window.isHidden = true
    ProbeRunLoop.run(for: 0.15)
    record("hidden")
    events.removeAll()
    window.rootViewController = replacement
    record("returned")
    ProbeRunLoop.run(for: 0.15)
    record("settled")
    window.isHidden = false
    record("shownReturned")
    ProbeRunLoop.run(for: 0.15)
    record("shownSettled")
    r.snapshotCurrent("shownHierarchy", window)
}
