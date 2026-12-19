// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
private final class InheritedTintLogDetached {
    var labels: [String] = []
    var colors: [[Double]] = []
}

@MainActor
private final class InheritedTintViewDetached: UIView {
    var label = "?"
    var log: InheritedTintLogDetached?

    override func tintColorDidChange() {
        super.tintColorDidChange()
        log?.labels.append(label)
        log?.colors.append(inheritedTintComponentsDetached(self))
    }
}

@MainActor
private func inheritedTintComponentsDetached(_ view: UIView) -> [Double] {
    var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
    let converted = view.tintColor?.getRed(&red, green: &green, blue: &blue, alpha: &alpha) ?? false
    return [converted ? 1 : 0, Double(red), Double(green), Double(blue), Double(alpha)]
}

@MainActor
func probe_UIKit_UIView_tint_inherited_equal_attachment_detached(_ r: Recorder) {
    let destination = UIView()
    let root = InheritedTintViewDetached()
    let child = InheritedTintViewDetached()
    let log = InheritedTintLogDetached()
    root.label = "root"
    child.label = "child"
    root.addSubview(child)
    root.log = log
    child.log = log

    r.record("destinationTint", inheritedTintComponentsDetached(destination))
    r.record("before", [root, child].map { inheritedTintComponentsDetached($0) })
    destination.addSubview(root)
    r.record("order", log.labels)
    r.record("callbackColors", log.colors)
    r.record("after", [root, child].map { inheritedTintComponentsDetached($0) })
    r.record("inWindow", [root, child].map { $0.window != nil })

}
