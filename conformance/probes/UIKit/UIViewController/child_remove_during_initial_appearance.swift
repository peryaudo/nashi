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
    var onLoad: (() -> Void)?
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
    override func viewDidLoad() {
        super.viewDidLoad()
        note("didLoad")
        let action = onLoad
        onLoad = nil
        action?()
    }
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
private func attach(_ child: ObservedController, to parent: ObservedController) {
    parent.note("beforeAttach")
    parent.addChild(child)
    child.note("afterAddChild")
    child.view.frame = CGRect(x: 10, y: 90, width: 120, height: 150)
    parent.view.addSubview(child.view)
    child.note("afterSubview")
    child.didMove(toParent: parent)
    child.note("afterMove")
    parent.note("afterAttach")
}

@MainActor
private func remove(_ child: ObservedController) {
    child.note("beforeRemove")
    child.willMove(toParent: nil)
    child.note("afterWill")
    child.view.removeFromSuperview()
    child.note("afterRemoveView")
    child.removeFromParent()
    child.note("afterRemoveParent")
}

@MainActor
func probe_UIKit_UIViewController_child_remove_during_initial_appearance(_ r: Recorder) {
    let journal = Journal()
    let a = ObservedController("A", journal)
    let b = ObservedController("B", journal)
    a.onLoad = { [weak a] in
        if let a { attach(b, to: a) }
    }
    let window = UIWindow(frame: UIScreen.main.bounds)
    defer {
        window.isHidden = true
        window.rootViewController = nil
    }
    window.rootViewController = a
    window.makeKeyAndVisible()
    a.note("showReturned")
    remove(b)
    r.record("removed", b.parent == nil && a.children.isEmpty && b.viewIfLoaded?.superview == nil)
    ProbeRunLoop.run(for: 0.06)
    b.note("removalSettled")
    r.record("detachedAfterSettling", b.parent == nil && a.children.isEmpty && b.viewIfLoaded?.window == nil)
    attach(b, to: a)
    ProbeRunLoop.run(for: 0.06)
    b.note("reattachmentSettled")
    r.record("contained", b.parent === a && a.children.count == 1 && a.children.first === b)
    r.record("attached", b.viewIfLoaded?.superview === a.viewIfLoaded && b.viewIfLoaded?.window === window)
    r.record("events", journal.entries)
}
