// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor private func reads(_ r: Recorder, _ key: String, _ object: NSObject) {
    r.record(key + ".element", object.isAccessibilityElement)
    r.record(key + ".label", object.accessibilityLabel)
    r.record(key + ".value", object.accessibilityValue)
    r.record(key + ".traits", object.accessibilityTraits.rawValue)
}

@MainActor
func probe_UIKit_ObjectAccessibility_defaults_bar_button_items(_ r: Recorder) {
    let label = UILabel()
    label.text = "x"
    r.record("labelElement", label.isAccessibilityElement)
    let disabled = UIBarButtonItem(title: "Save", style: .plain, target: nil, action: nil)
    disabled.isEnabled = false
    reads(r, "disabled", disabled)
    let untitled: String? = nil
    reads(r, "untitled", UIBarButtonItem(title: untitled, style: .plain, target: nil, action: nil))
    let image = UIGraphicsImageRenderer(size: CGSize(width: 20, height: 20)).image { context in
        UIColor.black.setFill()
        context.fill(CGRect(x: 4, y: 4, width: 12, height: 12))
    }
    reads(r, "image", UIBarButtonItem(image: image, style: .plain, target: nil, action: nil))
    reads(r, "done", UIBarButtonItem(barButtonSystemItem: .done, target: nil, action: nil))
    reads(r, "flexibleSpace", UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil))
    let custom = UILabel(frame: CGRect(x: 0, y: 0, width: 40, height: 20))
    custom.text = "Inside"
    reads(r, "custom", UIBarButtonItem(customView: custom))
}
