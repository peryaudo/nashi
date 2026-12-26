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

@MainActor private func entriesRead(_ r: Recorder, _ key: String, _ array: NSArray) {
    let list: [Any] = array.accessibilityElements ?? []
    let same: [Bool] = list.enumerated().map { index, element in
        index < array.count && (element as AnyObject) === (array[index] as AnyObject)
    }
    r.record(key + ".sameAtPosition", same)
}

@MainActor
func probe_UIKit_ObjectAccessibility_defaults_value_and_collection_objects(_ r: Recorder) {
    dump(r, "color", UIColor(red: 0.2, green: 0.4, blue: 0.6, alpha: 1))
    dump(r, "image", UIImage())
    dump(r, "navigationItem", UINavigationItem(title: "Inbox"))
    let layer = CALayer()
    layer.name = "badge"
    layer.frame = CGRect(x: 5, y: 6, width: 70, height: 25)
    dump(r, "layer", layer)
    let entries = [NSObject(), NSObject()]
    let mutable = NSMutableArray(array: entries)
    dump(r, "array", mutable)
    entriesRead(r, "array", mutable)
    let immutable = NSArray(array: entries)
    dump(r, "immutable", immutable)
    entriesRead(r, "immutable", immutable)
    dump(r, "empty", NSArray())
    mutable.accessibilityElements = [NSObject()]
    mutable.accessibilityElements = nil
    r.record("rewritten.elementsIsNil", mutable.accessibilityElements == nil)
    r.record("rewritten.elementsCount", mutable.accessibilityElements?.count ?? -1)
    entriesRead(r, "rewritten", mutable)
}
