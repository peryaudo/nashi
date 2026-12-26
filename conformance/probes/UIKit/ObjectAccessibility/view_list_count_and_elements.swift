// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor private func element(_ r: Recorder, _ key: String, _ view: UIView, at index: Int, _ items: [NSObject]) {
    let found = view.accessibilityElement(at: index)
    r.record(key + ".isNil", found == nil)
    var position = -1
    if let found {
        position = items.firstIndex { $0 === (found as AnyObject) } ?? -1
    }
    r.record(key + ".position", position)
}

@MainActor
func probe_UIKit_ObjectAccessibility_view_list_count_and_elements(_ r: Recorder) {
    let view = UIView(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
    let items: [NSObject] = [NSObject(), UIView()]
    view.accessibilityElements = [items[1], items[0]]
    r.record("list.count", view.accessibilityElementCount())
    element(r, "list.first", view, at: 0, items)
    element(r, "list.second", view, at: 1, items)
    view.accessibilityElements = []
    r.record("empty.count", view.accessibilityElementCount())
    element(r, "empty.first", view, at: 0, items)
    view.accessibilityElements = nil
    r.record("removed.count", view.accessibilityElementCount())
    element(r, "removed.first", view, at: 0, items)
    let onlyNil = UIView(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
    onlyNil.accessibilityElements = nil
    r.record("onlyNil.count", onlyNil.accessibilityElementCount())
}
