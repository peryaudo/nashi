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
    override func viewWillDisappear(_ animated: Bool) { super.viewWillDisappear(animated); note("willDisappear", animated) }
    override func viewDidDisappear(_ animated: Bool) { super.viewDidDisappear(animated); note("didDisappear", animated) }
    override func viewWillLayoutSubviews() { super.viewWillLayoutSubviews(); note("willLayout") }
    override func viewDidLayoutSubviews() { super.viewDidLayoutSubviews(); note("didLayout") }
    override func viewSafeAreaInsetsDidChange() { super.viewSafeAreaInsetsDidChange(); note("safeArea") }
}

@MainActor
private func attach(_ child: ObservedController, to parent: ObservedController, finish: Bool = true) {
    parent.addChild(child)
    child.view.frame = CGRect(x: 10, y: 90, width: 120, height: 150)
    parent.view.addSubview(child.view)
    if finish { child.didMove(toParent: parent) }
}

@MainActor
func probe_UIKit_UIViewController_hierarchy_overFullScreen(_ r: Recorder) {
    let journal = Journal()
    let a = ObservedController("A", journal)
    let b = ObservedController("B", journal)
    let window = UIWindow(frame: UIScreen.main.bounds)
    defer {
        if a.presentedViewController != nil { a.dismiss(animated: false) }
        window.isHidden = true
        window.rootViewController = nil
    }
    window.rootViewController = a
    window.makeKeyAndVisible()
    ProbeRunLoop.run(for: 0.06)
    journal.entries.removeAll()
    b.modalPresentationStyle = .overFullScreen
    var completed = false
    a.present(b, animated: false) { b.note("presentationCompletion"); completed = true }
    b.note("presentReturned")
    _ = ProbeRunLoop.run(until: { completed }, timeout: 0.65)
    r.record("completed", completed)
    r.record("frame", [Double(b.view.frame.minX), Double(b.view.frame.minY), Double(b.view.frame.width), Double(b.view.frame.height)])
    r.record("count", window.subviews.count)
    r.snapshotCurrent("presented", window)
    journal.entries.removeAll()
    var dismissed = false
    a.dismiss(animated: false) { b.note("dismissCompletion"); dismissed = true }
    b.note("dismissReturned")
    _ = ProbeRunLoop.run(until: { dismissed }, timeout: 0.65)
    r.record("dismissed", dismissed)
    r.record("afterCount", window.subviews.count)
    r.snapshotCurrent("afterDismissal", window)
    r.record("events", journal.entries)
}
