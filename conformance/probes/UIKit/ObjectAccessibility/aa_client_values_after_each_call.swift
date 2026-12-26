// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor private func state(_ r: Recorder, _ key: String, _ label: UILabel, _ toggle: UISwitch) {
    r.record(key + ".label.element", label.isAccessibilityElement)
    r.record(key + ".label.label", label.accessibilityLabel)
    r.record(key + ".label.value", label.accessibilityValue)
    r.record(key + ".label.traits", label.accessibilityTraits.rawValue)
    r.record(key + ".toggle.element", toggle.isAccessibilityElement)
    r.record(key + ".toggle.label", toggle.accessibilityLabel)
    r.record(key + ".toggle.value", toggle.accessibilityValue)
    r.record(key + ".toggle.traits", toggle.accessibilityTraits.rawValue)
}

@MainActor private func item(_ r: Recorder, _ key: String) {
    let item = UIBarButtonItem(title: "Edit", style: .plain, target: nil, action: nil)
    r.record(key + ".element", item.isAccessibilityElement)
    r.record(key + ".label", item.accessibilityLabel)
    r.record(key + ".value", item.accessibilityValue)
    r.record(key + ".traits", item.accessibilityTraits.rawValue)
}

@MainActor
func probe_UIKit_ObjectAccessibility_aa_client_values_after_each_call(_ r: Recorder) {
    item(r, "barItemAtStart")
    let label = UILabel()
    label.text = "x"
    let toggle = UISwitch()
    let object = NSObject()
    let view = UIView()
    state(r, "initial", label, toggle)
    state(r, "initialAgain", label, toggle)
    _ = object.isAccessibilityElement
    state(r, "afterElementRead", label, toggle)
    _ = object.accessibilityLabel
    state(r, "afterLabelRead", label, toggle)
    _ = object.accessibilityValue
    state(r, "afterValueRead", label, toggle)
    _ = object.accessibilityTraits
    state(r, "afterTraitsRead", label, toggle)
    _ = object.accessibilityFrame
    state(r, "afterFrameRead", label, toggle)
    _ = object.accessibilityHint
    state(r, "afterHintRead", label, toggle)
    _ = object.accessibilityElements
    state(r, "afterObjectElementsRead", label, toggle)
    object.accessibilityElements = [NSObject()]
    state(r, "afterObjectElementsWrite", label, toggle)
    _ = view.accessibilityElements
    state(r, "afterViewElementsRead", label, toggle)
    view.accessibilityElements = [NSObject()]
    state(r, "afterViewElementsWrite", label, toggle)
    _ = object.accessibilityActivate()
    state(r, "afterObjectActivate", label, toggle)
    ProbeRunLoop.run(for: 0.1)
    state(r, "afterRunLoop", label, toggle)
    let newLabel = UILabel()
    newLabel.text = "x"
    state(r, "newViews", newLabel, UISwitch())
    item(r, "barItemAtEnd")
}
