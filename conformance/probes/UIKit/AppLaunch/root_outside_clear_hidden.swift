// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class ContentRootOutsideClearHidden: UIView {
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

private final class ControllerRootOutsideClearHidden: UIViewController {
    let content = ContentRootOutsideClearHidden(frame: .zero)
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
func probe_UIKit_AppLaunch_root_outside_clear_hidden(_ r: Recorder) {
    let window = UIWindow(frame: CGRect(x: 5, y: 11, width: 133, height: 187))
    let controller = ControllerRootOutsideClearHidden()
    var events: [String] = []
    controller.observe = { events.append("controller." + $0) }
    controller.content.observe = { events.append("content." + $0) }
    defer {
        controller.observe = nil
        controller.content.observe = nil
        window.isHidden = true
        window.rootViewController = nil
    }

    func record(_ phase: String) {
        r.record(phase + "Events", events)
        r.record(phase + "Window", [window.isHidden, window.isKeyWindow, window.rootViewController == nil])
        r.record(phase + "View", [controller.isViewLoaded, controller.content.superview != nil,
                                  controller.content.window === window])
        r.record(phase + "Children", window.subviews.count)
    }

    window.rootViewController = controller
    window.makeKeyAndVisible()
    ProbeRunLoop.run(for: 0.15)
    record("appeared")
    events.removeAll()
    window.isHidden = true
    record("hideReturned")
    ProbeRunLoop.run(for: 0.15)
    record("hideSettled")
    events.removeAll()
    window.rootViewController = nil
    record("returned")
    ProbeRunLoop.run(for: 0.15)
    record("settled")
    r.snapshotCurrent("settledHierarchy", window)
}
