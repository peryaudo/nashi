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
func probe_UIKit_ObjectAccessibility_writes_on_plain_object(_ r: Recorder) {
    let object = NSObject()
    object.isAccessibilityElement = true
    object.accessibilityLabel = "Delete"
    object.accessibilityValue = "3 items"
    object.accessibilityHint = "Removes the row"
    object.accessibilityTraits = [.button, .selected]
    object.accessibilityFrame = CGRect(x: 4.5, y: -8, width: 120, height: 33)
    dump(r, "written", object)
    object.isAccessibilityElement = false
    object.accessibilityLabel = ""
    object.accessibilityValue = ""
    object.accessibilityHint = ""
    object.accessibilityTraits = []
    object.accessibilityFrame = .zero
    dump(r, "emptied", object)
    object.accessibilityLabel = nil
    object.accessibilityValue = nil
    object.accessibilityHint = nil
    dump(r, "cleared", object)
}
