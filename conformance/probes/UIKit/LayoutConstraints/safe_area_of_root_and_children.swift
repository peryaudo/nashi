// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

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
func probe_UIKit_LayoutConstraints_safe_area_of_root_and_children(_ r: Recorder) {
    let controller = UIViewController()
    onScreen(controller) { _ in
        let root: UIView = controller.view
        let height = root.bounds.height
        let width = root.bounds.width
        let full = UIView(frame: root.bounds)
        let partly = UIView(frame: CGRect(x: 0, y: 20, width: 100, height: 200))
        let inside = UIView(frame: CGRect(x: 30, y: 200, width: 100, height: 100))
        for v in [full, partly, inside] { root.addSubview(v) }
        root.layoutIfNeeded()
        ProbeRunLoop.run(for: 0.06)
        r.record("size", [Double(width), Double(height)])
        r.record("root", root.safeAreaLayoutGuide.layoutFrame)
        r.record("rootMargins", values(root.layoutMargins))
        r.record("full", full.safeAreaLayoutGuide.layoutFrame)
        r.record("fullMargins", values(full.layoutMargins))
        r.record("partly", partly.safeAreaLayoutGuide.layoutFrame)
        r.record("partlyMargins", values(partly.layoutMargins))
        r.record("inside", inside.safeAreaLayoutGuide.layoutFrame)
        r.record("insideMargins", values(inside.layoutMargins))
    }
}
