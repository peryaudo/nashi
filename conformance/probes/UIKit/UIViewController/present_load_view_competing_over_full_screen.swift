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
    var onLoading: (() -> Void)?
    init(_ label: String, _ journal: Journal) {
        self.label = label
        self.journal = journal
        super.init(nibName: nil, bundle: nil)
    }
    required init?(coder: NSCoder) { return nil }

    func state() -> [String: Any] {
        [
            "who": label,
            "loaded": isViewLoaded,
            "attached": viewIfLoaded?.superview != nil,
            "window": viewIfLoaded?.window != nil,
            "presenting": isBeingPresented,
            "dismissing": isBeingDismissed,
            "presented": (presentedViewController as? ObservedController)?.label ?? "-",
            "presenter": (presentingViewController as? ObservedController)?.label ?? "-"
        ]
    }
    func note(_ event: String, _ animated: Bool? = nil) {
        var entry = state()
        entry["event"] = event
        entry["animated"] = animated.map { String($0) } ?? "-"
        journal.entries.append(entry)
    }
    override func loadView() {
        view = UIView(frame: .zero)
        note("load")
        let action = onLoading
        onLoading = nil
        action?()
    }
    override func viewDidLoad() {
        super.viewDidLoad()
        note("didLoad")
    }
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
func probe_UIKit_UIViewController_present_load_view_competing_over_full_screen(_ r: Recorder) {
    let journal = Journal()
    let a = ObservedController("A", journal)
    let b = ObservedController("B", journal)
    let c = ObservedController("C", journal)
    let controllers = [a, b, c]
    let window = UIWindow(frame: UIScreen.main.bounds)
    defer {
        b.onLoading = nil
        if window.rootViewController?.presentedViewController != nil {
            window.rootViewController?.dismiss(animated: false)
        }
        window.isHidden = true
        window.rootViewController = nil
    }
    window.rootViewController = a
    window.makeKeyAndVisible()
    ProbeRunLoop.run(for: 0.06)
    b.modalPresentationStyle = .overFullScreen

    func state() -> [String: Any] {
        ["root": (window.rootViewController as? ObservedController)?.label ?? "-",
         "controllers": controllers.map { $0.state() }]
    }
    journal.entries.removeAll()
    var checkpoints: [[String: Any]] = []
    func checkpoint(_ name: String) {
        let entry: [String: Any] = ["event": name, "state": state()]
        checkpoints.append(entry)
        journal.entries.append(entry)
    }

    var firstCompleted = false
    var retryCompleted = false
    c.modalPresentationStyle = .overFullScreen
    var competingCompleted = false
    b.onLoading = {
        checkpoint("beforeCompetingPresent")
        a.present(c, animated: false) {
            c.note("competingCompletion")
            competingCompleted = true
            checkpoint("competingCompletion")
        }
        checkpoint("competingPresentReturned")
    }
    a.present(b, animated: false) {
        b.note("firstCompletion")
        firstCompleted = true
        checkpoint("firstCompletion")
    }
    checkpoint("firstPresentReturned")
    ProbeRunLoop.run(for: 0.12)
    checkpoint("firstSettled")
    r.record("firstCompleted", firstCompleted)
    r.record("competingCompleted", competingCompleted)
    if c.presentingViewController != nil && c.viewIfLoaded?.window != nil {
        c.dismiss(animated: false) {
            c.note("competingDismissalCompletion")
            checkpoint("competingDismissalCompletion")
        }
        ProbeRunLoop.run(for: 0.12)
        checkpoint("competingDismissalSettled")
    }
    let retryAttempted = b.viewIfLoaded?.window == nil || b.presentingViewController == nil
    if retryAttempted {
        checkpoint("beforeRetry")
        a.present(b, animated: false) {
            b.note("retryCompletion")
            retryCompleted = true
            checkpoint("retryCompletion")
        }
        checkpoint("retryReturned")
        ProbeRunLoop.run(for: 0.12)
        checkpoint("retrySettled")
    }
    r.record("retryAttempted", retryAttempted)
    r.record("retryCompleted", retryCompleted)
    r.record("checkpoints", checkpoints)
    r.record("events", journal.entries)
}
