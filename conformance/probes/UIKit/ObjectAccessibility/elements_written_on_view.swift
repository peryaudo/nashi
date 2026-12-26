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
func probe_UIKit_ObjectAccessibility_elements_written_on_view(_ r: Recorder) {
    let owner = UIView(frame: CGRect(x: 0, y: 0, width: 200, height: 100))
    let child = UILabel()
    child.text = "child"
    child.isAccessibilityElement = true
    owner.addSubview(child)
    let stranger = NSObject()
    let other = UIView()
    describe(r, "initial", owner, [stranger, child, other])
    owner.accessibilityElements = [stranger, child, other, child]
    describe(r, "written", owner, [stranger, child, other])
    r.record("strangerKeepsNoSuperview", other.superview == nil)
    r.record("subviewCount", owner.subviews.count)
}
