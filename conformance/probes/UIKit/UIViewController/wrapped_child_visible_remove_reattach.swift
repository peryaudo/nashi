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
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        note("didAppear", animated)
    }
    override func viewWillDisappear(_ animated: Bool) { super.viewWillDisappear(animated); note("willDisappear", animated) }
    override func viewDidDisappear(_ animated: Bool) { super.viewDidDisappear(animated); note("didDisappear", animated) }
    override func viewWillLayoutSubviews() { super.viewWillLayoutSubviews(); note("willLayout") }
    override func viewDidLayoutSubviews() { super.viewDidLayoutSubviews(); note("didLayout") }
    override func viewSafeAreaInsetsDidChange() { super.viewSafeAreaInsetsDidChange(); note("safeArea") }
}

@MainActor
func probe_UIKit_UIViewController_wrapped_child_visible_remove_reattach(_ r: Recorder) {
    let journal = Journal()
    let a = ObservedController("A", journal)
    let b = ObservedController("B", journal)
    let wrapper = UIView(frame: CGRect(x: 10, y: 90, width: 180, height: 240))
    let window = UIWindow(frame: UIScreen.main.bounds)
    defer {
        window.isHidden = true
        window.rootViewController = nil
    }

    func state() -> [String: Bool] {
        [
            "contained": b.parent === a && a.children.count == 1 && a.children.first === b,
            "childInWrapper": b.viewIfLoaded?.superview === wrapper,
            "wrapperInRoot": a.viewIfLoaded.map { wrapper.superview === $0 } ?? false,
            "childInWindow": b.viewIfLoaded?.window === window,
            "wrapperInWindow": wrapper.window === window
        ]
    }
    func mark(_ event: String) {
        b.note(event, nil, a)
        journal.entries.append(["event": event, "hierarchy": state()])
    }

    window.rootViewController = a
    window.makeKeyAndVisible()
    ProbeRunLoop.run(for: 0.06)
    journal.entries.removeAll()
    a.addChild(b)
    b.note("afterAddChild", nil, a)
    b.view.frame = CGRect(x: 12, y: 20, width: 90, height: 110)
    mark("beforeChildInWrapper")
    wrapper.addSubview(b.view)
    mark("afterChildInWrapper")
    mark("beforeWrapperInRoot")
    a.view.addSubview(wrapper)
    mark("afterWrapperInRoot")
    b.didMove(toParent: a)
    mark("afterMove")
    ProbeRunLoop.run(for: 0.06)
    mark("attachmentSettled")
    r.record("initialAttachment", state())
    mark("beforeWrapperRemoval")
    wrapper.removeFromSuperview()
    mark("afterWrapperRemoval")
    ProbeRunLoop.run(for: 0.06)
    mark("removalSettled")
    r.record("afterRemoval", state())
    mark("beforeWrapperReattachment")
    a.view.addSubview(wrapper)
    mark("afterWrapperReattachment")
    ProbeRunLoop.run(for: 0.06)
    mark("reattachmentSettled")
    r.record("finalAttachment", state())
    r.record("events", journal.entries)
}
