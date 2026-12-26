// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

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
func probe_UIKit_ObjectAccessibility_writes_stay_with_their_object(_ r: Recorder) {
    let first = NSObject()
    let second = NSObject()
    first.accessibilityLabel = "First"
    first.accessibilityTraits = .header
    second.accessibilityHint = "Second hint"
    second.isAccessibilityElement = true
    dump(r, "first", first)
    dump(r, "second", second)
}
