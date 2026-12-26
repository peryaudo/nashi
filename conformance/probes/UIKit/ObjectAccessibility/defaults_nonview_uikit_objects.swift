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
func probe_UIKit_ObjectAccessibility_defaults_nonview_uikit_objects(_ r: Recorder) {
    let controller = UIViewController()
    controller.title = "Screen"
    dump(r, "controller", controller)
    dump(r, "gesture", UITapGestureRecognizer())
    // What an item reads before a write depends on whether an accessibility client was started earlier in the process.
    let barItem = UIBarButtonItem(title: "Done", style: .plain, target: nil, action: nil)
    barItem.isAccessibilityElement = true
    barItem.accessibilityLabel = "Finish"
    barItem.accessibilityTraits = .header
    dump(r, "barItem", barItem)
}
