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
func probe_UIKit_LayoutConstraints_violet_siskin_clearing(_ r: Recorder) {
    let controller = UIViewController()
    onScreen(controller) { _ in
        controller.additionalSafeAreaInsets = UIEdgeInsets(top: 8, left: 12, bottom: 16, right: 24)
        let root: UIView = controller.view
        let edge = UIView(frame: CGRect(x: 0, y: root.bounds.height - 150, width: 150, height: 150))
        root.addSubview(edge)
        let a = box(edge)
        let g = edge.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            a.leftAnchor.constraint(equalTo: g.leftAnchor),
            a.topAnchor.constraint(equalTo: g.topAnchor),
            a.rightAnchor.constraint(equalTo: g.rightAnchor),
            a.bottomAnchor.constraint(equalTo: g.bottomAnchor)])
        root.layoutIfNeeded()
        ProbeRunLoop.run(for: 0.06)
        r.record("insets", values(edge.safeAreaInsets))
        r.record("pinned", a.frame)
        r.record("margins", values(edge.layoutMargins))
    }
}
