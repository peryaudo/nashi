// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class OverridingModel: NSObject {
    var log: [String] = []
    var stored = "own"
    override var isAccessibilityElement: Bool {
        get { true }
        set { log.append("element=\(newValue)") }
    }
    override var accessibilityLabel: String? {
        get { "label " + stored }
        set { log.append("label=\(newValue ?? "nil")") }
    }
    override var accessibilityValue: String? {
        get { "value " + stored }
        set { log.append("value=\(newValue ?? "nil")") }
    }
    override var accessibilityHint: String? {
        get { "hint " + stored }
        set { log.append("hint=\(newValue ?? "nil")") }
    }
    override var accessibilityTraits: UIAccessibilityTraits {
        get { .link }
        set { log.append("traits=\(newValue.rawValue)") }
    }
    override var accessibilityFrame: CGRect {
        get { CGRect(x: 1, y: 2, width: 3, height: 4) }
        set { log.append("frame=\(Int(newValue.width))") }
    }
    override var accessibilityElements: [Any]? {
        get { ["x", "y"] }
        set { log.append("elements=\(newValue?.count ?? -1)") }
    }
}
@MainActor private func dump(_ r: Recorder, _ key: String, _ o: NSObject) {
    r.record(key + ".element", o.isAccessibilityElement)
    r.record(key + ".label", o.accessibilityLabel)
    r.record(key + ".value", o.accessibilityValue)
    r.record(key + ".hint", o.accessibilityHint)
    r.record(key + ".traits", o.accessibilityTraits.rawValue)
    let f = o.accessibilityFrame
    r.record(key + ".frame", [Double(f.origin.x), Double(f.origin.y), Double(f.width), Double(f.height)], as: .geometry)
    let list = o.accessibilityElements
    r.record(key + ".elementsIsNil", list == nil)
    r.record(key + ".elementsCount", list?.count ?? -1)
}

@MainActor
func probe_UIKit_ObjectAccessibility_override_read_through_base_types(_ r: Recorder) {
    let model = OverridingModel()
    let base: NSObject = model
    dump(r, "asObject", base)
    model.stored = "changed"
    let any: AnyObject = model
    r.record("anyLabel", any.accessibilityLabel ?? nil)
    r.record("anyValue", any.accessibilityValue ?? nil)
    r.record("anyHint", any.accessibilityHint ?? nil)
    r.record("writesSeen", model.log)
}
