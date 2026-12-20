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
    var forward = true
    var afterWillDisappear: (() -> Void)?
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
    override func viewDidLoad() { super.viewDidLoad(); note("didLoad"); onLoad?() }
    override func willMove(toParent parent: UIViewController?) { super.willMove(toParent: parent); note("willMove", nil, parent) }
    override func didMove(toParent parent: UIViewController?) { super.didMove(toParent: parent); note("didMove", nil, parent) }
    override func viewWillAppear(_ animated: Bool) { super.viewWillAppear(animated); note("willAppear", animated) }
    override func viewIsAppearing(_ animated: Bool) { super.viewIsAppearing(animated); note("isAppearing", animated) }
    override func viewDidAppear(_ animated: Bool) { super.viewDidAppear(animated); note("didAppear", animated) }
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        note("willDisappear", animated)
        let action = afterWillDisappear
        afterWillDisappear = nil
        action?()
    }
    override func viewDidDisappear(_ animated: Bool) { super.viewDidDisappear(animated); note("didDisappear", animated) }
    override func viewWillLayoutSubviews() { super.viewWillLayoutSubviews(); note("willLayout") }
    override func viewDidLayoutSubviews() { super.viewDidLayoutSubviews(); note("didLayout") }
    override func viewSafeAreaInsetsDidChange() { super.viewSafeAreaInsetsDidChange(); note("safeArea") }
}

@MainActor
func probe_UIKit_UIViewController_replace_root_from_presenter_will_disappear(_ r: Recorder) {
    let journal = Journal()
    let a = ObservedController("A", journal)
    let b = ObservedController("B", journal)
    let d = ObservedController("D", journal)
    let controllers = [a, b, d]
    let window = UIWindow(frame: UIScreen.main.bounds)
    defer {
        a.afterWillDisappear = nil
        if b.presentingViewController != nil { b.dismiss(animated: false) }
        if d.presentedViewController != nil { d.dismiss(animated: false) }
        window.isHidden = true
        window.rootViewController = nil
    }
    window.rootViewController = a
    window.makeKeyAndVisible()
    ProbeRunLoop.run(for: 0.06)
    b.modalPresentationStyle = .fullScreen

    func state() -> [String: Any] {
        [
            "root": (window.rootViewController as? ObservedController)?.label ?? "-",
            "presented": controllers.map { ($0.presentedViewController as? ObservedController)?.label ?? "-" },
            "presenters": controllers.map { ($0.presentingViewController as? ObservedController)?.label ?? "-" },
            "attached": controllers.map { $0.viewIfLoaded?.window === window },
            "loaded": controllers.map { $0.isViewLoaded }
        ]
    }

    journal.entries.removeAll()
    var beforeReplacement: [String: Any] = [:]
    var replacementReturned: [String: Any] = [:]
    var replacementEvents: [[String: Any]] = []
    a.afterWillDisappear = {
        beforeReplacement = state()
        a.note("beforeRootReplacement")
        window.rootViewController = d
        d.note("rootReplacementReturned")
        replacementReturned = state()
        replacementEvents = journal.entries
    }
    var completed = false
    a.present(b, animated: false) {
        b.note("presentationCompletion")
        completed = true
    }
    b.note("presentReturned")
    r.record("presentReturned", state())
    r.record("immediateCompletion", completed)
    ProbeRunLoop.run(for: 0.2)
    r.record("beforeReplacement", beforeReplacement)
    r.record("replacementReturned", replacementReturned)
    r.record("replacementEvents", replacementEvents)
    r.record("settled", state())
    r.record("completed", completed)
    r.record("settledEvents", journal.entries)
    window.layoutIfNeeded()
    d.viewIfLoaded?.layoutIfNeeded()
    r.record("afterLayout", state())
    r.record("completedAfterLayout", completed)
    r.record("events", journal.entries)
}
