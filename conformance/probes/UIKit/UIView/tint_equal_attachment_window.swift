// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
private final class EqualTintLogWindow {
    var order: [Int] = []
    var colors: [[Double]] = []
}

@MainActor
private final class EqualTintViewWindow: UIView {
    var log: EqualTintLogWindow?
    func components() -> [Double] {
        var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
        let converted = tintColor?.getRed(&red, green: &green, blue: &blue, alpha: &alpha) ?? false
        return [converted ? 1 : 0, Double(red), Double(green), Double(blue), Double(alpha)]
    }
    override func tintColorDidChange() {
        super.tintColorDidChange()
        log?.order.append(tag)
        log?.colors.append(components())
    }
}

@MainActor
func probe_UIKit_UIView_tint_equal_attachment_window(_ r: Recorder) {
    let log = EqualTintLogWindow()
    let parent = EqualTintViewWindow(), root = EqualTintViewWindow()
    let inherited = EqualTintViewWindow(), explicit = EqualTintViewWindow()
    parent.tag = 1; root.tag = 2; inherited.tag = 3; explicit.tag = 4
    for v in [parent, root, inherited, explicit] { v.log = log }
    parent.tintColor = .red
    root.tintColor = .red
    explicit.tintColor = .blue
    root.addSubview(inherited)
    root.addSubview(explicit)
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 200, height: 300))
    window.addSubview(parent)
    let views = [parent, root, inherited, explicit]
    r.record("before", views.map { $0.components() })
    log.order.removeAll()
    log.colors.removeAll()
    parent.addSubview(root)
    r.record("order", log.order)
    r.record("callbackColors", log.colors)
    r.record("after", views.map { $0.components() })
    r.record("inWindow", views.map { $0.window != nil })
    withExtendedLifetime(window) {}
}
