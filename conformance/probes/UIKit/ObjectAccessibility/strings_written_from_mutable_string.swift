// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_ObjectAccessibility_strings_written_from_mutable_string(_ r: Recorder) {
    let object = NSObject()
    let label = NSMutableString(string: "before")
    let value = NSMutableString(string: "one")
    let hint = NSMutableString(string: "tap")
    object.accessibilityLabel = label as String
    object.accessibilityValue = value as String
    object.accessibilityHint = hint as String
    label.append(" after")
    value.append(" two")
    hint.setString("hold")
    r.record("label", object.accessibilityLabel)
    r.record("value", object.accessibilityValue)
    r.record("hint", object.accessibilityHint)
}
