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
    var onWillAppear: (() -> Void)?
    var onDidAppear: (() -> Void)?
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
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        note("willAppear", animated)
        let action = onWillAppear
        onWillAppear = nil
        action?()
    }
    override func viewIsAppearing(_ animated: Bool) { super.viewIsAppearing(animated); note("isAppearing", animated) }
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        note("didAppear", animated)
        let action = onDidAppear
        onDidAppear = nil
        action?()
    }
    override func viewWillDisappear(_ animated: Bool) { super.viewWillDisappear(animated); note("willDisappear", animated) }
    override func viewDidDisappear(_ animated: Bool) { super.viewDidDisappear(animated); note("didDisappear", animated) }
    override func viewWillLayoutSubviews() { super.viewWillLayoutSubviews(); note("willLayout") }
    override func viewDidLayoutSubviews() { super.viewDidLayoutSubviews(); note("didLayout") }
    override func viewSafeAreaInsetsDidChange() { super.viewSafeAreaInsetsDidChange(); note("safeArea") }
}

@MainActor
private func attach(_ child: ObservedController, to parent: ObservedController, frame: CGRect) {
    parent.note("beforeAttach")
    parent.addChild(child)
    child.note("afterAddChild", nil, parent)
    child.view.frame = frame
    child.note("beforeSubview", nil, parent)
    parent.view.addSubview(child.view)
    child.note("afterSubview", nil, parent)
    child.didMove(toParent: parent)
    child.note("afterMove", nil, parent)
    parent.note("afterAttach")
}

@MainActor
func probe_UIKit_UIViewController_nested_attach_from_root_did_appear(_ r: Recorder) {
    let journal = Journal()
    let a = ObservedController("A", journal)
    let k = ObservedController("K", journal)
    let m = ObservedController("M", journal)
    k.onWillAppear = { [weak k] in
        guard let k else { return }
        attach(m, to: k, frame: CGRect(x: 12, y: 20, width: 90, height: 110))
    }
    a.onDidAppear = { [weak a] in
        guard let a else { return }
        attach(k, to: a, frame: CGRect(x: 10, y: 90, width: 180, height: 240))
    }
    let window = UIWindow(frame: UIScreen.main.bounds)
    defer {
        window.isHidden = true
        window.rootViewController = nil
    }
    window.rootViewController = a
    window.makeKeyAndVisible()
    ProbeRunLoop.run(for: 0.06)
    a.note("settled")
    k.note("settled", nil, a)
    m.note("settled", nil, k)
    r.record("contained", [k.parent === a && a.children.count == 1 && a.children.first === k,
                           m.parent === k && k.children.count == 1 && k.children.first === m])
    r.record("attached", [k.viewIfLoaded?.superview === a.viewIfLoaded && k.viewIfLoaded?.window === window,
                          m.viewIfLoaded?.superview === k.viewIfLoaded && m.viewIfLoaded?.window === window])
    r.record("events", journal.entries)
}
