// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor private func describe(_ r: Recorder, _ key: String, _ owner: NSObject, _ items: [NSObject]) {
    let read = owner.accessibilityElements
    r.record(key + ".isNil", read == nil)
    r.record(key + ".count", read?.count ?? -1)
    let list: [Any] = read ?? []
    let positions: [Int] = list.map { element in
        items.firstIndex { $0 === (element as AnyObject) } ?? -1
    }
    r.record(key + ".positions", positions)
    r.record(key + ".ownerIsElement", owner.isAccessibilityElement)
    r.record(key + ".itemsAreElements", items.map { $0.isAccessibilityElement })
}

@MainActor
func probe_UIKit_ObjectAccessibility_meadow_stone_rests(_ r: Recorder) {
    let owner = UIControl()
    let items: [NSObject] = [UILabel(), NSObject(), UISwitch(), CALayer()]
    for item in items {
        item.isAccessibilityElement = false
    }
    items[2].isAccessibilityElement = true
    owner.accessibilityElements = [items[3], items[0], items[2]]
    describe(r, "written", owner, items)
    owner.accessibilityElements = []
    describe(r, "emptied", owner, items)
    owner.accessibilityElements = [items[1], items[1]]
    describe(r, "doubled", owner, items)
}
