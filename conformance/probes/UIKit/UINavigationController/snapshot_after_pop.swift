// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
private func navigationStructure(_ r: Recorder, _ nav: UINavigationController, content: UIViewController) {
    let root = nav.view!
    let bar = nav.navigationBar
    let body = content.view!
    var order: [String] = []
    func visit(_ view: UIView) {
        if view === bar { order.append("bar"); return }
        if view === body { order.append("content"); return }
        for child in view.subviews { visit(child) }
    }
    visit(root)
    r.record("publicOrder", order)
    r.record("barAttached", bar.isDescendant(of: root))
    r.record("contentAttached", body.isDescendant(of: root))
    r.record("barHidden", bar.isHidden)
    r.record("barAlpha", Double(bar.alpha))
    let frame = bar.convert(bar.bounds, to: root)
    r.record("barFrame", [Double(frame.minX), Double(frame.minY), Double(frame.width), Double(frame.height)], as: .geometry)
    let bounds = bar.bounds
    r.record("barBounds", [Double(bounds.minX), Double(bounds.minY), Double(bounds.width), Double(bounds.height)], as: .geometry)
    let inset = body.safeAreaInsets
    r.record("contentInsets", [Double(inset.top), Double(inset.left), Double(inset.bottom), Double(inset.right)], as: .geometry)
    r.snapshotCurrent("contentHierarchy", body)
}

@MainActor
func probe_UIKit_UINavigationController_snapshot_after_pop(_ r: Recorder) {
    let a = UIViewController()
    a.view.backgroundColor = .white
    a.title = "Library"
    let nav = UINavigationController(rootViewController: a)
    let b = UIViewController()
    b.view.backgroundColor = .white
    b.title = "Chapter"
    let window = UIWindow(frame: UIScreen.main.bounds)
    defer { window.isHidden = true; window.rootViewController = nil }
    window.rootViewController = nav
    window.makeKeyAndVisible()
    ProbeRunLoop.run(for: 0.06)
    nav.pushViewController(b, animated: false)
    ProbeRunLoop.run(for: 0.06)
    _ = nav.popViewController(animated: false)
    ProbeRunLoop.run(for: 0.06)
    navigationStructure(r, nav, content: a)
}
