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
    var forward = true
    init(_ label: String, _ journal: Journal) {
        self.label = label
        self.journal = journal
        super.init(nibName: nil, bundle: nil)
    }
    required init?(coder: NSCoder) { return nil }
    override var shouldAutomaticallyForwardAppearanceMethods: Bool { forward }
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
func probe_UIKit_UIViewController_forwarding_disabled_visible_manual_disappearance(_ r: Recorder) {
    let journal = Journal()
    let a = ObservedController("A", journal)
    let b = ObservedController("B", journal)
    a.forward = false
    let window = UIWindow(frame: UIScreen.main.bounds)
    defer {
        window.isHidden = true
        window.rootViewController = nil
    }
    window.rootViewController = a
    window.makeKeyAndVisible()
    ProbeRunLoop.run(for: 0.06)
    journal.entries.removeAll()

    b.note("beforeAddChild", nil, a)
    a.addChild(b)
    b.note("afterAddChild", nil, a)
    b.view.frame = CGRect(x: 10, y: 90, width: 120, height: 150)
    b.note("beforeSubview", nil, a)
    a.view.addSubview(b.view)
    b.note("afterSubview", nil, a)
    b.didMove(toParent: a)
    b.note("afterMove", nil, a)
    ProbeRunLoop.run(for: 0.06)
    b.note("attachmentSettled", nil, a)
    r.record("initialAttachment", b.viewIfLoaded?.superview === a.viewIfLoaded && b.viewIfLoaded?.window === window)
    b.note("beforeBeginAppearance", nil, a)
    b.beginAppearanceTransition(true, animated: false)
    b.note("afterBeginAppearance", nil, a)
    b.endAppearanceTransition()
    b.note("afterEndAppearance", nil, a)
    ProbeRunLoop.run(for: 0.06)
    b.note("appearanceSettled", nil, a)
    b.note("beforeRemoveView", nil, a)
    b.view.removeFromSuperview()
    b.note("afterRemoveView", nil, a)
    ProbeRunLoop.run(for: 0.06)
    b.note("removalSettled", nil, a)
    b.note("beforeBeginDisappearance", nil, a)
    b.beginAppearanceTransition(false, animated: false)
    b.note("afterBeginDisappearance", nil, a)
    b.endAppearanceTransition()
    b.note("afterEndDisappearance", nil, a)
    ProbeRunLoop.run(for: 0.06)
    b.note("disappearanceSettled", nil, a)
    r.record("contained", b.parent === a && a.children.count == 1 && a.children.first === b)
    r.record("detached", b.viewIfLoaded?.superview == nil && b.viewIfLoaded?.window == nil)
    r.record("events", journal.entries)
}
