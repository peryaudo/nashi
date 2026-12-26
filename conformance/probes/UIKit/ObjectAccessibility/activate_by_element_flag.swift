// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_ObjectAccessibility_activate_by_element_flag(_ r: Recorder) {
    let object = NSObject()
    let view = UIView()
    let button = UIButton(type: .system)
    let items: [(String, NSObject)] = [("object", object), ("view", view), ("button", button)]
    for (key, item) in items {
        item.isAccessibilityElement = false
        r.record(key + ".notElement", item.accessibilityActivate())
        item.isAccessibilityElement = true
        r.record(key + ".element", item.accessibilityActivate())
    }
}
