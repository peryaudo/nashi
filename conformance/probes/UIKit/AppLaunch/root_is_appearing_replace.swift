// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class ReentrantContentRootIsAppearingReplace: UIView {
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

private final class ReentrantControllerRootIsAppearingReplace: UIViewController {
    let content = ReentrantContentRootIsAppearingReplace(frame: .zero)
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
func probe_UIKit_AppLaunch_root_is_appearing_replace(_ r: Recorder) {
    let first = UIWindow(frame: CGRect(x: 3, y: 7, width: 129, height: 181))
    let original = ReentrantControllerRootIsAppearingReplace()
    let other = ReentrantControllerRootIsAppearingReplace()
    let windows = [first]
    let controllers = [original, other]
    var events: [String] = []
    var states: [[Bool]] = []
    var fired = false
    var armed = false

    func state() -> [Bool] {
        windows.flatMap { window in
            [window.isHidden, window.isKeyWindow,
             window.rootViewController === original, window.rootViewController === other,
             window.rootViewController == nil,
             original.content.window === window, other.content.window === window]
        } + controllers.flatMap { controller in
            [controller.isViewLoaded, controller.content.superview != nil]
        }
    }

    func log(_ event: String) {
        events.append(event)
        states.append(state())
    }

    func observe(_ event: String) {
        log(event)
        guard armed, !fired, event == "original.isAppearing" else { return }
        fired = true
        log("mutation.begin")
        first.rootViewController = other
        log("mutation.end")
    }

    original.observe = { observe("original." + $0) }
    other.observe = { observe("other." + $0) }
    original.content.observe = { observe("original.content." + $0) }
    other.content.observe = { observe("other.content." + $0) }
    defer {
        for controller in controllers {
            controller.observe = nil
            controller.content.observe = nil
        }
        for window in windows { window.isHidden = true }
        for window in windows { window.rootViewController = nil }
    }

    armed = true
    first.rootViewController = original
    first.makeKeyAndVisible()
    r.record("returnedEvents", events)
    r.record("returnedStates", states)
    r.record("returnedState", state())
    r.record("returnedMutation", fired)
    for (index, window) in windows.enumerated() {
        r.snapshotCurrent("returnedHierarchy" + String(index), window)
    }
    r.record("afterSnapshotEvents", events)
    ProbeRunLoop.run(for: 0.15)
    r.record("settledEvents", events)
    r.record("settledStates", states)
    r.record("settledState", state())
    r.record("settledMutation", fired)
    for (index, window) in windows.enumerated() {
        r.snapshotCurrent("settledHierarchy" + String(index), window)
    }
}
