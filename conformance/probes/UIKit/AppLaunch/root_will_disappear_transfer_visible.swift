// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class ContentRootWillDisappearTransferVisible: UIView {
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

private final class ControllerRootWillDisappearTransferVisible: UIViewController {
    let content = ContentRootWillDisappearTransferVisible(frame: .zero)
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

private final class WindowRootWillDisappearTransferVisible: UIWindow {
    var observe: ((String) -> Void)?

    override func becomeKey() {
        observe?("become.enter")
        super.becomeKey()
        observe?("become")
        observe?("become.exit")
    }

    override func resignKey() {
        observe?("resign.enter")
        super.resignKey()
        observe?("resign")
        observe?("resign.exit")
    }
}

@MainActor
func probe_UIKit_AppLaunch_root_will_disappear_transfer_visible(_ r: Recorder) {
    let first = WindowRootWillDisappearTransferVisible(frame: CGRect(x: 3, y: 7, width: 129, height: 181))
    let second = WindowRootWillDisappearTransferVisible(frame: CGRect(x: 13, y: 17, width: 143, height: 197))
    let original = ControllerRootWillDisappearTransferVisible()
    let other = ControllerRootWillDisappearTransferVisible()
    let incoming = ControllerRootWillDisappearTransferVisible()
    let windows = [first, second]
    let controllers = [original, other, incoming]
    var events: [String] = []
    var states: [[Bool]] = []
    var mutationShapes: [[[Int]]] = []
    var fired = false
    var armed = false

    func state() -> [Bool] {
        windows.flatMap { window in
            [window.isHidden, window.isKeyWindow,
             window.rootViewController === original,
             window.rootViewController === other,
             window.rootViewController === incoming,
             window.rootViewController == nil,
             original.content.window === window,
             other.content.window === window,
             incoming.content.window === window]
        } + controllers.flatMap { controller in
            [controller.isViewLoaded, controller.content.superview != nil]
        }
    }

    // Child counts per window, then per root view: owning window, depth and index of its chain.
    func shape() -> [[Int]] {
        var result = [windows.map { $0.subviews.count }]
        for controller in controllers {
            var node: UIView = controller.content
            var below = node
            var depth = 0
            while let parent = node.superview {
                below = node
                node = parent
                depth += 1
            }
            let owner = windows.firstIndex { $0 === node } ?? -1
            let chain = owner < 0 ? -1 : (windows[owner].subviews.firstIndex { $0 === below } ?? -1)
            result.append([owner, depth, chain])
        }
        return result
    }

    func log(_ event: String) {
        events.append(event)
        states.append(state())
    }

    func observe(_ event: String) {
        log(event)
        guard armed, !fired, event == "original.willDisappear" else { return }
        fired = true
        log("mutation.begin")
        mutationShapes.append(shape())
        second.rootViewController = first.rootViewController
        log("mutation.end")
        mutationShapes.append(shape())
    }

    original.observe = { observe("original." + $0) }
    original.content.observe = { observe("original.content." + $0) }
    other.observe = { observe("other." + $0) }
    other.content.observe = { observe("other.content." + $0) }
    incoming.observe = { observe("incoming." + $0) }
    incoming.content.observe = { observe("incoming.content." + $0) }
    first.observe = { observe("first." + $0) }
    second.observe = { observe("second." + $0) }
    defer {
        for controller in controllers {
            controller.observe = nil
            controller.content.observe = nil
        }
        for window in windows { window.observe = nil }
        for window in windows { window.isHidden = true }
        for window in windows { window.rootViewController = nil }
    }

    second.isHidden = false
    ProbeRunLoop.run(for: 0.12)
    events.removeAll()
    states.removeAll()
    first.rootViewController = original
    first.makeKeyAndVisible()
    ProbeRunLoop.run(for: 0.12)
    events.removeAll()
    states.removeAll()
    armed = true
    first.rootViewController = incoming
    r.record("returnedEvents", events)
    r.record("returnedStates", states)
    r.record("returnedState", state())
    r.record("returnedShape", shape())
    r.record("returnedMutation", fired)
    ProbeRunLoop.run(for: 0.15)
    r.record("settledEvents", events)
    r.record("settledStates", states)
    r.record("settledState", state())
    r.record("settledShape", shape())
    r.record("settledMutation", fired)
    r.record("mutationShapes", mutationShapes)
    for (index, window) in windows.enumerated() {
        r.snapshotCurrent("settledHierarchy" + String(index), window)
    }
}
