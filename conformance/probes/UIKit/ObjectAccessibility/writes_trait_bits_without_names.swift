// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_ObjectAccessibility_writes_trait_bits_without_names(_ r: Recorder) {
    let object = NSObject()
    let view = UIView()
    let values: [UInt64] = [1 << 40, (1 << 45) | 1, UInt64.max]
    for (index, value) in values.enumerated() {
        object.accessibilityTraits = UIAccessibilityTraits(rawValue: value)
        view.accessibilityTraits = UIAccessibilityTraits(rawValue: value)
        r.record("object\(index)", String(object.accessibilityTraits.rawValue))
        r.record("view\(index)", String(view.accessibilityTraits.rawValue))
    }
}
