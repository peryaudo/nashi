// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_TextAttributes_underline_style_stored_struct(_ r: Recorder) {
    let s = NSAttributedString(string: "a", attributes: [.underlineStyle: NSUnderlineStyle.single])
    let value = s.attribute(.underlineStyle, at: 0, effectiveRange: nil)
    r.record("present", value != nil)
    r.record("int", value as? Int)
    r.record("number", (value as? NSNumber)?.intValue)
    r.record("style", (value as? NSUnderlineStyle)?.rawValue)
}
