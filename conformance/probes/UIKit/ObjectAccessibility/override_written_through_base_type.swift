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

@MainActor
func probe_UIKit_ObjectAccessibility_override_written_through_base_type(_ r: Recorder) {
    let model = OverridingModel()
    let base: NSObject = model
    base.isAccessibilityElement = false
    base.accessibilityLabel = "L"
    base.accessibilityValue = nil
    base.accessibilityHint = "H"
    base.accessibilityTraits = .image
    base.accessibilityFrame = CGRect(x: 0, y: 0, width: 9, height: 9)
    base.accessibilityElements = [model]
    r.record("setterLog", model.log)
    r.record("labelAfter", base.accessibilityLabel)
}
