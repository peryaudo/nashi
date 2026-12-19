// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
private final class InheritedTintLogNestedWindow {
    var labels: [String] = []
    var colors: [[Double]] = []
}

@MainActor
private final class InheritedTintViewNestedWindow: UIView {
    var label = "?"
    var log: InheritedTintLogNestedWindow?

    override func tintColorDidChange() {
        super.tintColorDidChange()
        log?.labels.append(label)
        log?.colors.append(inheritedTintComponentsNestedWindow(self))
    }
}

@MainActor
private func inheritedTintComponentsNestedWindow(_ view: UIView) -> [Double] {
    var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
    let converted = view.tintColor?.getRed(&red, green: &green, blue: &blue, alpha: &alpha) ?? false
    return [converted ? 1 : 0, Double(red), Double(green), Double(blue), Double(alpha)]
}

@MainActor
func probe_UIKit_UIView_tint_inherited_equal_attachment_nested_window(_ r: Recorder) {
    let window = UIWindow(frame: CGRect(x: 10, y: 20, width: 200, height: 300))
    let destination = UIView()
    window.addSubview(destination)
    let root = InheritedTintViewNestedWindow()
    let child = InheritedTintViewNestedWindow()
    let log = InheritedTintLogNestedWindow()
    root.label = "root"
    child.label = "child"
    root.addSubview(child)
    root.log = log
    child.log = log

    r.record("destinationTint", inheritedTintComponentsNestedWindow(destination))
    r.record("before", [root, child].map { inheritedTintComponentsNestedWindow($0) })
    destination.addSubview(root)
    r.record("order", log.labels)
    r.record("callbackColors", log.colors)
    r.record("after", [root, child].map { inheritedTintComponentsNestedWindow($0) })
    r.record("inWindow", [root, child].map { $0.window != nil })
    withExtendedLifetime(window) {}
}
