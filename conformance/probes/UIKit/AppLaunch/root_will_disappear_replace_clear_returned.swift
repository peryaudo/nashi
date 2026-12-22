// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class ContentRootWillDisappearReplaceClearReturned: UIView {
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

private final class ControllerRootWillDisappearReplaceClearReturned: UIViewController {
    let content = ContentRootWillDisappearReplaceClearReturned(frame: .zero)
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
func probe_UIKit_AppLaunch_root_will_disappear_replace_clear_returned(_ r: Recorder) {
    let window = UIWindow(frame: CGRect(x: 3, y: 7, width: 129, height: 181))
    let original = ControllerRootWillDisappearReplaceClearReturned()
    let incoming = ControllerRootWillDisappearReplaceClearReturned()
    let third = ControllerRootWillDisappearReplaceClearReturned()
    let controllers = [original, incoming, third]
    var events: [String] = []
    var armed = false

    // Index in window.subviews of the chain that holds the view, or -1 when it is not in the window.
    func position(_ view: UIView) -> Int {
        var node = view
        while let parent = node.superview {
            if parent === window {
                return window.subviews.firstIndex { $0 === node } ?? -1
            }
            node = parent
        }
        return -1
    }

    func record(_ phase: String) {
        r.record(phase + "Events", events)
        r.record(phase + "Root", [window.rootViewController === original,
                                  window.rootViewController === incoming,
                                  window.rootViewController === third,
                                  window.rootViewController == nil])
        r.record(phase + "Views", controllers.map { controller in
            [controller.isViewLoaded, controller.content.superview != nil, controller.content.window === window]
        })
        r.record(phase + "Children", window.subviews.count)
        r.record(phase + "Positions", controllers.map { position($0.content) })
    }

    func observe(_ event: String) {
        events.append(event)
        guard armed, event == "original.willDisappear" else { return }
        armed = false
        events.append("mutation.begin")
        window.rootViewController = third
        events.append("mutation.end")
    }

    original.observe = { observe("original." + $0) }
    original.content.observe = { observe("original.content." + $0) }
    incoming.observe = { observe("incoming." + $0) }
    incoming.content.observe = { observe("incoming.content." + $0) }
    third.observe = { observe("third." + $0) }
    third.content.observe = { observe("third.content." + $0) }
    defer {
        for controller in controllers {
            controller.observe = nil
            controller.content.observe = nil
        }
        window.isHidden = true
        window.rootViewController = nil
    }

    window.rootViewController = original
    window.makeKeyAndVisible()
    ProbeRunLoop.run(for: 0.15)
    record("appeared")
    events.removeAll()
    armed = true
    window.rootViewController = incoming
    record("returned")
    window.rootViewController = nil
    record("cleared")
    ProbeRunLoop.run(for: 0.15)
    record("settled")
    r.snapshotCurrent("settledHierarchy", window)
}
