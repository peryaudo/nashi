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
func probe_UIKit_UIViewController_settled_child_move_between_containers(_ r: Recorder) {
    let journal = Journal()
    let a = ObservedController("A", journal)
    let k = ObservedController("K", journal)
    let l = ObservedController("L", journal)
    let m = ObservedController("M", journal)
    attach(k, to: a, frame: CGRect(x: 10, y: 90, width: 180, height: 240))
    attach(l, to: a, frame: CGRect(x: 210, y: 90, width: 180, height: 240))
    attach(m, to: k, frame: CGRect(x: 12, y: 20, width: 90, height: 110))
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
        ["rootChildren": a.children.map { ($0 as? ObservedController)?.label ?? "-" },
         "oldChildren": k.children.map { ($0 as? ObservedController)?.label ?? "-" },
         "newChildren": l.children.map { ($0 as? ObservedController)?.label ?? "-" },
         "parent": (m.parent as? ObservedController)?.label ?? "-",
         "inOldView": m.viewIfLoaded?.superview === k.viewIfLoaded,
         "inNewView": m.viewIfLoaded?.superview === l.viewIfLoaded,
         "inWindow": [k.viewIfLoaded?.window === window, l.viewIfLoaded?.window === window, m.viewIfLoaded?.window === window]]
    }
    r.record("beforeMove", state())
    m.note("beforeAddChild", nil, l)
    l.addChild(m)
    m.note("afterAddChild", nil, l)
    r.record("afterAddChild", state())
    m.note("beforeSubview", nil, l)
    l.view.addSubview(m.view)
    m.note("afterSubview", nil, l)
    r.record("afterSubview", state())
    m.didMove(toParent: l)
    m.note("afterMove", nil, l)
    r.record("afterMove", state())
    ProbeRunLoop.run(for: 0.06)
    m.note("moveSettled", nil, l)
    r.record("settled", state())
    r.record("events", journal.entries)
}
