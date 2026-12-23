// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_TextAttributes_attachment_attribute_over_ordinary_text(_ r: Recorder) {
    let a = NSTextAttachment()
    let s = NSMutableAttributedString(string: "abc")
    s.addAttribute(.attachment, value: a, range: NSRange(location: 0, length: 3))
    var effective = NSRange()
    let held = s.attribute(.attachment, at: 0, effectiveRange: &effective)
    r.record("kept", held != nil)
    r.record("range", held == nil ? [] : [effective.location, effective.length])
    r.record("string", s.string)
    let made = NSAttributedString(string: "q", attributes: [.attachment: a])
    r.record("madeKept", made.attribute(.attachment, at: 0, effectiveRange: nil) != nil)
}
