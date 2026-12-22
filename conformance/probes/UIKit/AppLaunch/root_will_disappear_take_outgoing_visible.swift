// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class ContentRootWillDisappearTakeOutgoingVisible: UIView {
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

private final class ControllerRootWillDisappearTakeOutgoingVisible: UIViewController {
    let content = ContentRootWillDisappearTakeOutgoingVisible(frame: .zero)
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
func probe_UIKit_AppLaunch_root_will_disappear_take_outgoing_visible(_ r: Recorder) {
    let destination = UIWindow(frame: CGRect(x: 3, y: 7, width: 129, height: 181))
    let source = UIWindow(frame: CGRect(x: 13, y: 17, width: 143, height: 197))
    let x = ControllerRootWillDisappearTakeOutgoingVisible()
    let y = ControllerRootWillDisappearTakeOutgoingVisible()
    let z = ControllerRootWillDisappearTakeOutgoingVisible()
    let windows = [destination, source]
    let controllers = [x, y, z]
    var events: [String] = []
    var armed = false

    func record(_ phase: String) {
        r.record(phase + "Events", events)
        r.record(phase + "Roots", windows.map { window in
            controllers.map { window.rootViewController === $0 }
        })
        r.record(phase + "Views", controllers.map { controller in
            [controller.isViewLoaded, controller.content.superview != nil,
             controller.content.window === destination, controller.content.window === source]
        })
        r.record(phase + "Children", windows.map { $0.subviews.count })
    }

    func observe(_ event: String) {
        events.append(event)
        guard armed, event == "y.willDisappear" else { return }
        armed = false
        events.append("mutation.begin")
        destination.rootViewController = y
        events.append("mutation.end")
    }

    x.observe = { observe("x." + $0) }
    x.content.observe = { observe("x.content." + $0) }
    y.observe = { observe("y." + $0) }
    y.content.observe = { observe("y.content." + $0) }
    z.observe = { observe("z." + $0) }
    z.content.observe = { observe("z.content." + $0) }
    defer {
        for controller in controllers {
            controller.observe = nil
            controller.content.observe = nil
        }
        for window in windows { window.isHidden = true }
        for window in windows { window.rootViewController = nil }
    }

    destination.rootViewController = x
    destination.makeKeyAndVisible()
    source.rootViewController = y
    source.makeKeyAndVisible()
    ProbeRunLoop.run(for: 0.15)
    record("appeared")
    events.removeAll()
    armed = true
    source.rootViewController = z
    record("returned")
    ProbeRunLoop.run(for: 0.15)
    record("settled")
    for (index, window) in windows.enumerated() {
        r.snapshotCurrent("settledHierarchy" + String(index), window)
    }
}
