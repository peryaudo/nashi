// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
private func box(_ parent: UIView) -> UIView {
    let view = UIView()
    view.translatesAutoresizingMaskIntoConstraints = false
    parent.addSubview(view)
    return view
}

@MainActor
private func values(_ insets: UIEdgeInsets) -> [Double] {
    return [Double(insets.top), Double(insets.left), Double(insets.bottom), Double(insets.right)]
}

@MainActor
private func onScreen(_ controller: UIViewController, _ work: (UIWindow) -> Void) {
    let window = UIWindow(frame: UIScreen.main.bounds)
    defer {
        window.isHidden = true
        window.rootViewController = nil
    }
    window.rootViewController = controller
    window.makeKeyAndVisible()
    ProbeRunLoop.run(for: 0.06)
    work(window)
}

@MainActor
func probe_UIKit_LayoutConstraints_additional_safe_area_insets(_ r: Recorder) {
    let controller = UIViewController()
    onScreen(controller) { _ in
        let root: UIView = controller.view
        let a = box(root)
        let g = root.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            a.leftAnchor.constraint(equalTo: g.leftAnchor),
            a.topAnchor.constraint(equalTo: g.topAnchor),
            a.rightAnchor.constraint(equalTo: g.rightAnchor),
            a.bottomAnchor.constraint(equalTo: g.bottomAnchor)])
        root.layoutIfNeeded()
        r.record("before", a.frame)
        controller.additionalSafeAreaInsets = UIEdgeInsets(top: 15, left: 25, bottom: 35, right: 45)
        root.layoutIfNeeded()
        ProbeRunLoop.run(for: 0.06)
        r.record("after", a.frame)
        r.record("guide", g.layoutFrame)
        r.record("margins", values(root.layoutMargins))
    }
}
