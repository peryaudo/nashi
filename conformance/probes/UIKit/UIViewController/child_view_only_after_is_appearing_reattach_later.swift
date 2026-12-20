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
    var onLayoutAfterIsAppearing: (() -> Void)?
    private var hasIsAppearing = false
    private var hasDidAppear = false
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
    override func viewIsAppearing(_ animated: Bool) {
        super.viewIsAppearing(animated)
        note("isAppearing", animated)
        hasIsAppearing = true
    }
    override func viewDidAppear(_ animated: Bool) {
        hasDidAppear = true
        super.viewDidAppear(animated)
        note("didAppear", animated)
    }
    override func viewWillDisappear(_ animated: Bool) { super.viewWillDisappear(animated); note("willDisappear", animated) }
    override func viewDidDisappear(_ animated: Bool) { super.viewDidDisappear(animated); note("didDisappear", animated) }
    override func viewWillLayoutSubviews() {
        super.viewWillLayoutSubviews()
        note("willLayout")
        if hasIsAppearing, !hasDidAppear, let action = onLayoutAfterIsAppearing {
            onLayoutAfterIsAppearing = nil
            action()
        }
    }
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
private func removeView(_ child: ObservedController, from parent: ObservedController) {
    child.note("beforeRemoveView", nil, parent)
    child.view.removeFromSuperview()
    child.note("afterRemoveView", nil, parent)
}

@MainActor
private func reattachView(_ child: ObservedController, to parent: ObservedController) {
    child.note("beforeReattachView", nil, parent)
    parent.view.addSubview(child.view)
    child.note("afterReattachView", nil, parent)
}

@MainActor
func probe_UIKit_UIViewController_child_view_only_after_is_appearing_reattach_later(_ r: Recorder) {
    let journal = Journal()
    let a = ObservedController("A", journal)
    let b = ObservedController("B", journal)
    a.onLoad = { [weak a] in
        if let a { attach(b, to: a) }
    }
    var interrupted = false
    b.onLayoutAfterIsAppearing = { [weak a, weak b] in
        guard let a, let b else { return }
        interrupted = true
        removeView(b, from: a)
    }
    let window = UIWindow(frame: UIScreen.main.bounds)
    defer {
        window.isHidden = true
        window.rootViewController = nil
    }
    window.rootViewController = a
    window.makeKeyAndVisible()
    a.note("showReturned")
    ProbeRunLoop.run(for: 0.06)
    r.record("interrupted", interrupted)
    b.note("removalSettled", nil, a)
    r.record("detachedAfterSettling", b.viewIfLoaded?.superview == nil && b.viewIfLoaded?.window == nil)
    r.record("containedAfterSettling", b.parent === a && a.children.count == 1 && a.children.first === b)
    if interrupted { reattachView(b, to: a) }
    ProbeRunLoop.run(for: 0.06)
    b.note("reattachmentSettled", nil, a)
    r.record("contained", b.parent === a && a.children.count == 1 && a.children.first === b)
    r.record("attached", b.viewIfLoaded?.superview === a.viewIfLoaded && b.viewIfLoaded?.window === window)
    r.record("events", journal.entries)
}
