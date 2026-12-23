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
func probe_UIKit_LayoutConstraints_margins_without_safe_area_or_system_minimum(_ r: Recorder) {
    let controller = UIViewController()
    onScreen(controller) { _ in
        let root: UIView = controller.view
        let child = UIView(frame: root.bounds)
        root.addSubview(child)
        root.layoutIfNeeded()
        ProbeRunLoop.run(for: 0.06)
        r.record("defaultRoot", values(root.layoutMargins))
        r.record("defaultChild", values(child.layoutMargins))
        child.insetsLayoutMarginsFromSafeArea = false
        child.layoutIfNeeded()
        r.record("childWithoutSafeArea", values(child.layoutMargins))
        controller.viewRespectsSystemMinimumLayoutMargins = false
        root.layoutIfNeeded()
        ProbeRunLoop.run(for: 0.06)
        r.record("withoutMinimum", values(root.layoutMargins))
        root.insetsLayoutMarginsFromSafeArea = false
        root.layoutIfNeeded()
        ProbeRunLoop.run(for: 0.06)
        r.record("withoutBoth", values(root.layoutMargins))
    }
}
