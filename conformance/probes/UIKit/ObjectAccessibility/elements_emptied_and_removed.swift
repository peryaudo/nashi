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
func probe_UIKit_ObjectAccessibility_elements_emptied_and_removed(_ r: Recorder) {
    let item = NSObject()
    let owners: [(String, NSObject)] = [("object", NSObject()), ("view", UIView()), ("label", UILabel())]
    for (key, owner) in owners {
        owner.accessibilityElements = [item]
        owner.accessibilityElements = []
        describe(r, key + ".emptied", owner, [item])
        owner.accessibilityElements = [item]
        owner.accessibilityElements = nil
        describe(r, key + ".removed", owner, [item])
    }
}
