// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
private func visibleTexts(_ view: UIView) -> [String] {
    guard !view.isHidden, view.alpha > 0 else { return [] }
    if let label = view as? UILabel, let text = label.text {
        return [text]
    }
    return view.subviews.flatMap { visibleTexts($0) }
}

@MainActor
func probe_UIKit_UINavigationController_back_title_after_replacement(_ r: Recorder) {
    let first = UIViewController()
    first.title = "Trees"
    first.navigationItem.backButtonTitle = "Oak"
    let second = UIViewController()
    second.title = "Water"
    second.navigationItem.backButtonTitle = "Bay"
    let top = UIViewController()
    top.title = "Map"
    top.navigationItem.backButtonTitle = "Exit"

    let nav = UINavigationController(rootViewController: first)
    let window = UIWindow(frame: UIScreen.main.bounds)
    defer { window.isHidden = true; window.rootViewController = nil }
    window.rootViewController = nav
    window.makeKeyAndVisible()
    ProbeRunLoop.run(for: 0.06)
    nav.pushViewController(top, animated: false)
    ProbeRunLoop.run(for: 0.06)

    let bar = nav.navigationBar
    r.record("before.backItem", bar.backItem === first.navigationItem)
    r.record("before.requestedTitle", bar.backItem?.backButtonTitle)
    r.record("before.visibleTexts", visibleTexts(bar).sorted())

    nav.setViewControllers([second, top], animated: false)
    nav.view.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.06)
    r.record("after.backItem", bar.backItem === second.navigationItem)
    r.record("after.topItem", bar.topItem === top.navigationItem)
    r.record("after.requestedTitle", bar.backItem?.backButtonTitle)
    r.record("after.visibleTexts", visibleTexts(bar).sorted())
}
