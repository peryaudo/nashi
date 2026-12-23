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
func probe_UIKit_LayoutConstraints_views_pinned_to_safe_area_guide(_ r: Recorder) {
    let controller = UIViewController()
    onScreen(controller) { _ in
        let root: UIView = controller.view
        let a = box(root)
        let g = root.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            a.leftAnchor.constraint(equalTo: g.leftAnchor, constant: 4),
            a.topAnchor.constraint(equalTo: g.topAnchor, constant: 6),
            a.rightAnchor.constraint(equalTo: g.rightAnchor, constant: -8),
            a.bottomAnchor.constraint(equalTo: g.bottomAnchor, constant: -10)])
        let b = box(root)
        let m = root.layoutMarginsGuide
        NSLayoutConstraint.activate([
            b.leftAnchor.constraint(equalTo: m.leftAnchor),
            b.topAnchor.constraint(equalTo: m.topAnchor),
            b.widthAnchor.constraint(equalToConstant: 10),
            b.heightAnchor.constraint(equalToConstant: 10)])
        root.layoutIfNeeded()
        r.record("safeInsets", values(root.safeAreaInsets))
        r.record("safePinned", a.frame)
        r.record("marginPinned", b.frame)
    }
}
