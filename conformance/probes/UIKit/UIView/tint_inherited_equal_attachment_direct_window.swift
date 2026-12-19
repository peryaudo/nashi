// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
private final class InheritedTintLogDirectWindow {
    var labels: [String] = []
    var colors: [[Double]] = []
}

@MainActor
private final class InheritedTintViewDirectWindow: UIView {
    var label = "?"
    var log: InheritedTintLogDirectWindow?

    override func tintColorDidChange() {
        super.tintColorDidChange()
        log?.labels.append(label)
        log?.colors.append(inheritedTintComponentsDirectWindow(self))
    }
}

@MainActor
private func inheritedTintComponentsDirectWindow(_ view: UIView) -> [Double] {
    var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
    let converted = view.tintColor?.getRed(&red, green: &green, blue: &blue, alpha: &alpha) ?? false
    return [converted ? 1 : 0, Double(red), Double(green), Double(blue), Double(alpha)]
}

@MainActor
func probe_UIKit_UIView_tint_inherited_equal_attachment_direct_window(_ r: Recorder) {
    let window = UIWindow(frame: CGRect(x: 10, y: 20, width: 200, height: 300))
    let destination = window
    let root = InheritedTintViewDirectWindow()
    let child = InheritedTintViewDirectWindow()
    let log = InheritedTintLogDirectWindow()
    root.label = "root"
    child.label = "child"
    root.addSubview(child)
    root.log = log
    child.log = log

    r.record("destinationTint", inheritedTintComponentsDirectWindow(destination))
    r.record("before", [root, child].map { inheritedTintComponentsDirectWindow($0) })
    destination.addSubview(root)
    r.record("order", log.labels)
    r.record("callbackColors", log.colors)
    r.record("after", [root, child].map { inheritedTintComponentsDirectWindow($0) })
    r.record("inWindow", [root, child].map { $0.window != nil })
    withExtendedLifetime(window) {}
}
