// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
private final class Journal {
    var events: [String] = []
}

private final class InsetView: UIView {
    var onInsetChange: (() -> Void)?

    override func safeAreaInsetsDidChange() {
        super.safeAreaInsetsDidChange()
        onInsetChange?()
    }
}

private final class ChildController: UIViewController {
    let journal: Journal

    init(_ journal: Journal) {
        self.journal = journal
        super.init(nibName: nil, bundle: nil)
    }
    required init?(coder: NSCoder) { return nil }

    override func loadView() {
        let root = InsetView(frame: .zero)
        root.onInsetChange = { [journal] in journal.events.append("rootView") }
        view = root
    }

    override func viewSafeAreaInsetsDidChange() {
        super.viewSafeAreaInsetsDidChange()
        journal.events.append("controller")
    }
}

@MainActor
func probe_UIKit_UIViewController_safe_area_transform_then_additional(_ r: Recorder) {
    let journal = Journal()
    let parent = UIViewController()
    parent.view = UIView(frame: .zero)
    let child = ChildController(journal)
    parent.addChild(child)
    let root = child.view!
    root.frame = CGRect(x: 40, y: 20, width: 140, height: 120)
    let nested = InsetView(frame: CGRect(x: 15, y: 10, width: 100, height: 90))
    nested.onInsetChange = { journal.events.append("nestedView") }
    root.addSubview(nested)
    parent.view.addSubview(root)
    child.didMove(toParent: parent)

    let window = UIWindow(frame: UIScreen.main.bounds)
    defer { window.isHidden = true; window.rootViewController = nil }
    window.rootViewController = parent
    window.makeKeyAndVisible()
    ProbeRunLoop.run(for: 0.06)
    window.layoutIfNeeded()
    parent.view.layoutIfNeeded()
    root.layoutIfNeeded()

    func edges(_ view: UIView) -> [Double] {
        let inset = view.safeAreaInsets
        return [Double(inset.top), Double(inset.left), Double(inset.bottom), Double(inset.right)]
    }

    func observeChange(_ stage: String, _ change: () -> Void) {
        journal.events.removeAll()
        change()
        r.record(stage + "SetterCallbacks", journal.events)
        r.record(stage + "Immediate", [edges(root), edges(nested)])
        r.record(stage + "CallbacksAfterRead", journal.events)
        journal.events.removeAll()
        window.layoutIfNeeded()
        parent.view.layoutIfNeeded()
        root.layoutIfNeeded()
        r.record(stage + "LayoutCallbacks", journal.events)
        r.record(stage + "AfterLayout", [edges(root), edges(nested)])
        r.record(stage + "CallbacksAfterLayoutRead", journal.events)
    }

    r.record("initial", [edges(root), edges(nested)])
    observeChange("first") {
        root.transform = CGAffineTransform(rotationAngle: .pi / 6)
    }
    observeChange("second") {
        child.additionalSafeAreaInsets = UIEdgeInsets(top: 15, left: 3, bottom: 5, right: 7)
    }
}
