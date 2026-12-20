// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
private final class Journal {
    var entries: [[String: Any]] = []
}

private final class ObservedController: UIViewController {
    let label: String
    let journal: Journal
    init(_ label: String, _ journal: Journal) {
        self.label = label
        self.journal = journal
        super.init(nibName: nil, bundle: nil)
    }
    required init?(coder: NSCoder) { return nil }
    func note(_ event: String, _ animated: Bool? = nil, _ destination: UIViewController? = nil) {
        let loaded = viewIfLoaded
        let edges = loaded?.safeAreaInsets
        journal.entries.append([
            "who": label, "event": event, "animated": animated.map { String($0) } ?? "-",
            "destination": (destination as? ObservedController)?.label ?? "-",
            "parent": (parent as? ObservedController)?.label ?? "-",
            "destinationContains": destination?.children.contains { $0 === self } ?? false,
            "loaded": loaded != nil, "attached": loaded?.superview != nil, "window": loaded?.window != nil,
            "movingIn": isMovingToParent, "movingOut": isMovingFromParent,
            "presenting": isBeingPresented, "dismissing": isBeingDismissed,
            "presented": (presentedViewController as? ObservedController)?.label ?? "-",
            "presenter": (presentingViewController as? ObservedController)?.label ?? "-",
            "insets": edges.map { [$0.top, $0.left, $0.bottom, $0.right].map { Double($0) } } ?? []
        ])
    }
    override func loadView() { view = UIView(frame: .zero); note("load") }
    override func viewDidLoad() { super.viewDidLoad(); note("didLoad") }
    override func willMove(toParent parent: UIViewController?) { super.willMove(toParent: parent); note("willMove", nil, parent) }
    override func didMove(toParent parent: UIViewController?) { super.didMove(toParent: parent); note("didMove", nil, parent) }
    override func viewWillAppear(_ animated: Bool) { super.viewWillAppear(animated); note("willAppear", animated) }
    override func viewIsAppearing(_ animated: Bool) { super.viewIsAppearing(animated); note("isAppearing", animated) }
    override func viewDidAppear(_ animated: Bool) { super.viewDidAppear(animated); note("didAppear", animated) }
    override func viewWillDisappear(_ animated: Bool) { super.viewWillDisappear(animated); note("willDisappear", animated) }
    override func viewDidDisappear(_ animated: Bool) { super.viewDidDisappear(animated); note("didDisappear", animated) }
    override func viewWillLayoutSubviews() { super.viewWillLayoutSubviews(); note("willLayout") }
    override func viewDidLayoutSubviews() { super.viewDidLayoutSubviews(); note("didLayout") }
    override func viewSafeAreaInsetsDidChange() { super.viewSafeAreaInsetsDidChange(); note("safeArea") }
}

@MainActor
private func attach(_ child: ObservedController, to parent: ObservedController, frame: CGRect) {
    child.note("beforeAddChild", nil, parent)
    parent.addChild(child)
    child.note("afterAddChild", nil, parent)
    child.view.frame = frame
    child.note("beforeSubview", nil, parent)
    parent.view.addSubview(child.view)
    child.note("afterSubview", nil, parent)
    child.didMove(toParent: parent)
    child.note("afterMove", nil, parent)
}

@MainActor
private func remove(_ child: ObservedController, from parent: ObservedController) {
    child.note("beforeWillMove", nil, parent)
    child.willMove(toParent: nil)
    child.note("afterWillMove", nil, parent)
    child.note("beforeRemoveView", nil, parent)
    child.view.removeFromSuperview()
    child.note("afterRemoveView", nil, parent)
    child.removeFromParent()
    child.note("afterRemoveParent", nil, parent)
}

@MainActor
func probe_UIKit_UIViewController_settled_child_exchange_remove_first(_ r: Recorder) {
    let journal = Journal()
    let a = ObservedController("A", journal)
    let b = ObservedController("B", journal)
    let c = ObservedController("C", journal)
    let frame = CGRect(x: 10, y: 90, width: 120, height: 150)
    attach(b, to: a, frame: frame)
    let window = UIWindow(frame: UIScreen.main.bounds)
    defer {
        window.isHidden = true
        window.rootViewController = nil
    }
    window.rootViewController = a
    window.makeKeyAndVisible()
    ProbeRunLoop.run(for: 0.06)
    r.record("initialAppearance", journal.entries)
    journal.entries.removeAll()

    func state() -> [String: Any] {
        ["children": a.children.map { ($0 as? ObservedController)?.label ?? "-" },
         "contained": [b.parent === a, c.parent === a],
         "inRootView": [b.viewIfLoaded?.superview === a.viewIfLoaded, c.viewIfLoaded?.superview === a.viewIfLoaded],
         "inWindow": [b.viewIfLoaded?.window === window, c.viewIfLoaded?.window === window]]
    }
    remove(b, from: a)
    r.record("afterFirstOperation", state())
    attach(c, to: a, frame: frame)
    r.record("afterExchange", state())
    ProbeRunLoop.run(for: 0.06)
    b.note("exchangeSettled", nil, a)
    c.note("exchangeSettled", nil, a)
    r.record("settled", state())
    r.record("events", journal.entries)
}
