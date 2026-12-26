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
func probe_UIKit_ObjectAccessibility_elements_written_on_plain_object(_ r: Recorder) {
    let owner = NSObject()
    let a = NSObject()
    let b = NSObject()
    let c = UIView()
    b.isAccessibilityElement = true
    owner.accessibilityElements = [b, a, c]
    describe(r, "written", owner, [a, b, c])
    owner.accessibilityElements = [c]
    describe(r, "replaced", owner, [a, b, c])
    owner.accessibilityElements = [a, b, a]
    describe(r, "repeated", owner, [a, b, c])
}
