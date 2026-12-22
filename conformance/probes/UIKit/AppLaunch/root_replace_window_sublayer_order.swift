// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

private final class ContentRootReplaceWindowSublayerOrder: UIView {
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

private final class ControllerRootReplaceWindowSublayerOrder: UIViewController {
    let content = ContentRootReplaceWindowSublayerOrder(frame: .zero)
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
func probe_UIKit_AppLaunch_root_replace_window_sublayer_order(_ r: Recorder) {
    let window = UIWindow(frame: CGRect(x: 5, y: 9, width: 131, height: 183))
    let original = ControllerRootReplaceWindowSublayerOrder()
    let incoming = ControllerRootReplaceWindowSublayerOrder()
    let marker = CALayer()
    marker.frame = CGRect(x: 2, y: 4, width: 31, height: 43)
    let controllers = [original, incoming]
    var events: [String] = []
    original.observe = { events.append("original." + $0) }
    original.content.observe = { events.append("original.content." + $0) }
    incoming.observe = { events.append("incoming." + $0) }
    incoming.content.observe = { events.append("incoming.content." + $0) }
    defer {
        for controller in controllers {
            controller.observe = nil
            controller.content.observe = nil
        }
        marker.removeFromSuperlayer()
        window.isHidden = true
        window.rootViewController = nil
    }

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

    // The window's sublayers in order, each named by what owns it.
    func order() -> [String] {
        (window.layer.sublayers ?? []).map { layer in
            if layer === marker { return "marker" }
            if let index = window.subviews.firstIndex(where: { $0.layer === layer }) {
                return "subview" + String(index)
            }
            return "other"
        }
    }

    func record(_ phase: String) {
        r.record(phase + "Events", events)
        r.record(phase + "Children", window.subviews.count)
        r.record(phase + "Positions", controllers.map { position($0.content) })
        r.record(phase + "Sublayers", order())
    }

    window.rootViewController = original
    window.makeKeyAndVisible()
    ProbeRunLoop.run(for: 0.15)
    window.layer.addSublayer(marker)
    record("added")
    events.removeAll()
    window.rootViewController = incoming
    record("returned")
    ProbeRunLoop.run(for: 0.15)
    record("settled")
    r.snapshotCurrent("settledHierarchy", window)
}
