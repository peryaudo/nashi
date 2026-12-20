// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
private final class Journal {
    var entries: [String] = []
}
private final class SampleController: UIViewController {
    let name: String
    let journal: Journal
    var duringLoad: (() -> Void)?
    var duringWillAppear: (() -> Void)?
    var duringDidAppear: (() -> Void)?
    init(_ name: String, _ journal: Journal) {
        self.name = name
        self.journal = journal
        super.init(nibName: nil, bundle: nil)
        title = name
    }
    required init?(coder: NSCoder) { return nil }
    func note(_ event: String) {
        journal.entries.append(name + ":" + event + ":in=" + String(isMovingToParent) + ":out=" + String(isMovingFromParent) + ":nav=" + String(navigationController != nil))
    }
    override func loadView() { view = UIView(frame: .zero); view.backgroundColor = .white; note("load") }
    override func viewDidLoad() { super.viewDidLoad(); note("didLoad"); duringLoad?() }
    override func willMove(toParent parent: UIViewController?) { super.willMove(toParent: parent); note("willMove:" + String(parent != nil)) }
    override func didMove(toParent parent: UIViewController?) { super.didMove(toParent: parent); note("didMove:" + String(parent != nil)) }
    override func viewWillAppear(_ animated: Bool) { super.viewWillAppear(animated); note("willAppear:" + String(animated)); duringWillAppear?() }
    override func viewIsAppearing(_ animated: Bool) { super.viewIsAppearing(animated); note("isAppearing:" + String(animated)) }
    override func viewDidAppear(_ animated: Bool) { super.viewDidAppear(animated); note("didAppear:" + String(animated)); duringDidAppear?() }
    override func viewWillDisappear(_ animated: Bool) { super.viewWillDisappear(animated); note("willDisappear:" + String(animated)) }
    override func viewDidDisappear(_ animated: Bool) { super.viewDidDisappear(animated); note("didDisappear:" + String(animated)) }
    override func viewWillLayoutSubviews() { super.viewWillLayoutSubviews(); note("willLayout") }
    override func viewDidLayoutSubviews() { super.viewDidLayoutSubviews(); note("didLayout") }
    override func viewSafeAreaInsetsDidChange() { super.viewSafeAreaInsetsDidChange(); note("safeArea") }
}
@MainActor
private func names(_ controllers: [UIViewController]?) -> [String]? {
    controllers?.map { ($0 as? SampleController)?.name ?? "other" }
}
@MainActor
private func state(_ r: Recorder, _ key: String, _ nav: UINavigationController, _ controllers: [SampleController], includeBar: Bool = true) {
    r.record(key + ".stack", names(nav.viewControllers))
    r.record(key + ".children", names(nav.children))
    r.record(key + ".top", (nav.topViewController as? SampleController)?.name)
    r.record(key + ".visible", (nav.visibleViewController as? SampleController)?.name)
    r.record(key + ".navLoaded", nav.isViewLoaded)
    r.record(key + ".loaded", controllers.map { $0.isViewLoaded })
    r.record(key + ".parent", controllers.map { $0.parent === nav })
    r.record(key + ".attached", controllers.map { $0.viewIfLoaded?.superview != nil })
    r.record(key + ".nav", controllers.map { $0.navigationController === nav })
    if includeBar {
        r.record(key + ".items", (nav.navigationBar.items ?? []).map { $0.title ?? "<nil>" })
        r.record(key + ".itemIdentity", nav.navigationBar.topItem === nav.topViewController?.navigationItem)
    }
}

@MainActor
func probe_UIKit_UINavigationController_mixed_pushes_one_turn(_ r: Recorder) {
    let journal = Journal()
    let a = SampleController("A", journal)
    let b = SampleController("B", journal)
    let c = SampleController("C", journal)
    let d = SampleController("D", journal)
    let nav = UINavigationController(rootViewController: a)
    let window = UIWindow(frame: UIScreen.main.bounds)
    defer { window.isHidden = true; window.rootViewController = nil }
    window.rootViewController = nav
    window.makeKeyAndVisible()
    ProbeRunLoop.run(for: 0.06)
    journal.entries.removeAll()
    nav.pushViewController(b, animated: true)
    nav.pushViewController(c, animated: false)
    r.record("stackAtReturn", names(nav.viewControllers))
    let completed = ProbeRunLoop.run(until: {
        guard let top = nav.topViewController as? SampleController else { return false }
        return journal.entries.contains { $0.hasPrefix(top.name + ":didAppear:") } &&
        journal.entries.contains { $0.hasPrefix(a.name + ":didDisappear:") }
    }, timeout: 0.78)
    r.record("appearanceCompleted", completed)
    nav.view.layoutIfNeeded()
    ProbeRunLoop.turn(2)
    state(r, "settled", nav, [a, b, c, d])
    r.record("events", journal.entries)
}
