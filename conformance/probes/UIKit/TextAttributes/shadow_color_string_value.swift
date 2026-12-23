// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_TextAttributes_shadow_color_string_value(_ r: Recorder) {
    let shadow = NSShadow()
    shadow.shadowColor = "teal"
    let value = shadow.shadowColor
    r.record("isNil", value == nil)
    r.record("string", value as? String)
    r.record("isUIColor", value.map { $0 is UIColor })
    let text = NSMutableString(string: "plum")
    shadow.shadowColor = text
    text.append(" jam")
    let held = shadow.shadowColor
    r.record("mutable.same", held.map { ($0 as AnyObject) === text })
    r.record("mutable.content", (held as? NSString).map { $0 as String })
}
