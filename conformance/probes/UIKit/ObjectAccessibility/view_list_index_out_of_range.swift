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
func probe_UIKit_ObjectAccessibility_view_list_index_out_of_range(_ r: Recorder) {
    let view = UIView(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
    let items: [NSObject] = [NSObject(), NSObject()]
    view.accessibilityElements = [items[0], items[1]]
    element(r, "list.atCount", view, at: 2, items)
    element(r, "list.negative", view, at: -1, items)
    view.accessibilityElements = []
    element(r, "empty.negative", view, at: -1, items)
    view.accessibilityElements = nil
    element(r, "removed.negative", view, at: -1, items)
}
