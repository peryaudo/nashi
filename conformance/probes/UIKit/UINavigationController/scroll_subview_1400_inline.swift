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
private func scrollState(_ r: Recorder, _ key: String, _ scroll: UIScrollView) {
    r.record(key + ".offset", [Double(scroll.contentOffset.x), Double(scroll.contentOffset.y)])
    r.record(key + ".adjusted", edgeValues(scroll.adjustedContentInset))
    r.record(key + ".safe", edgeValues(scroll.safeAreaInsets))
}

@MainActor
func probe_UIKit_UINavigationController_scroll_subview_1400_inline(_ r: Recorder) {
    let a = UIViewController()
    a.title = "Library"
    let scroll = UIScrollView(frame: UIScreen.main.bounds)
    scroll.contentSize = CGSize(width: 300, height: 1400)
    a.view.addSubview(scroll)
    scroll.frame = a.view.bounds
    scroll.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    let nav = UINavigationController(rootViewController: a)
    nav.navigationBar.prefersLargeTitles = false
    let window = UIWindow(frame: UIScreen.main.bounds)
    defer { window.isHidden = true; window.rootViewController = nil }
    window.rootViewController = nav
    window.makeKeyAndVisible()
    ProbeRunLoop.run(for: 0.06)
    scrollState(r, "initial", scroll)
    let b = UIViewController()
    nav.pushViewController(b, animated: false)
    ProbeRunLoop.run(for: 0.06)
    _ = nav.popViewController(animated: false)
    ProbeRunLoop.run(for: 0.06)
    scrollState(r, "returned", scroll)
}
