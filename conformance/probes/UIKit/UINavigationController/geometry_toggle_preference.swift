// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private func rectValues(_ rect: CGRect) -> [Double] {
    [Double(rect.origin.x), Double(rect.origin.y), Double(rect.width), Double(rect.height)]
}
private func edgeValues(_ insets: UIEdgeInsets) -> [Double] {
    [Double(insets.top), Double(insets.left), Double(insets.bottom), Double(insets.right)]
}

@MainActor
private func geometry(_ r: Recorder, _ key: String, _ nav: UINavigationController, _ content: UIViewController) {
    let bar = nav.navigationBar
    r.record(key + ".barFrame", rectValues(bar.frame))
    r.record(key + ".barBounds", rectValues(bar.bounds))
    r.record(key + ".contentFrame", rectValues(content.view.convert(content.view.bounds, to: content.view.window)))
    r.record(key + ".contentInsets", edgeValues(content.view.safeAreaInsets))
    r.record(key + ".navigationInsets", edgeValues(nav.view.safeAreaInsets))
    r.record(key + ".barInsets", edgeValues(bar.safeAreaInsets))
}

@MainActor
func probe_UIKit_UINavigationController_geometry_toggle_preference(_ r: Recorder) {
    let a = UIViewController()
    a.view.backgroundColor = .white
    a.title = "Library"
    let nav = UINavigationController(rootViewController: a)
    a.navigationItem.largeTitleDisplayMode = .always
    let window = UIWindow(frame: UIScreen.main.bounds)
    defer { window.isHidden = true; window.rootViewController = nil }
    window.rootViewController = nav
    window.makeKeyAndVisible()
    ProbeRunLoop.run(for: 0.06)
    geometry(r, "initial", nav, a)
    nav.navigationBar.prefersLargeTitles = true
    geometry(r, "return0", nav, a)
    nav.view.layoutIfNeeded()
    geometry(r, "layout0", nav, a)
    ProbeRunLoop.run(for: 0.06)
    geometry(r, "settled0", nav, a)
    nav.navigationBar.prefersLargeTitles = false
    geometry(r, "return1", nav, a)
    nav.view.layoutIfNeeded()
    geometry(r, "layout1", nav, a)
    ProbeRunLoop.run(for: 0.06)
    geometry(r, "settled1", nav, a)
}
