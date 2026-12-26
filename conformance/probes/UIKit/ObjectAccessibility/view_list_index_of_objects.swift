// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_ObjectAccessibility_view_list_index_of_objects(_ r: Recorder) {
    let view = UIView(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
    let first = NSObject()
    let twice = UIView()
    let outsider = NSObject()
    view.accessibilityElements = [first, twice, NSObject(), twice]
    r.record("list.first", view.index(ofAccessibilityElement: first))
    r.record("list.twice", view.index(ofAccessibilityElement: twice))
    r.record("list.outsider", view.index(ofAccessibilityElement: outsider))
    view.accessibilityElements = []
    r.record("empty.first", view.index(ofAccessibilityElement: first))
    view.accessibilityElements = nil
    r.record("removed.first", view.index(ofAccessibilityElement: first))
    let new = UIView(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
    r.record("new.object", new.index(ofAccessibilityElement: first))
}
