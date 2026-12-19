// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
private final class MatchingHueLogWindow {
    var order: [Int] = []
    var colors: [[Double]] = []
}

@MainActor
private final class MatchingHueViewWindow: UIView {
    var log: MatchingHueLogWindow?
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
func probe_UIKit_UIView_matching_hues_inside_host(_ r: Recorder) {
    let log = MatchingHueLogWindow()
    let parent = MatchingHueViewWindow(), root = MatchingHueViewWindow()
    let inherited = MatchingHueViewWindow(), explicit = MatchingHueViewWindow()
    parent.tag = 1; root.tag = 2; inherited.tag = 3; explicit.tag = 4
    for v in [parent, root, inherited, explicit] { v.log = log }
    parent.tintColor = .green
    root.tintColor = .green
    explicit.tintColor = .purple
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
