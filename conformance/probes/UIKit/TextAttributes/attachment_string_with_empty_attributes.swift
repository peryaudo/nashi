// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_TextAttributes_attachment_string_with_empty_attributes(_ r: Recorder) {
    let a = NSTextAttachment()
    let s = NSAttributedString(attachment: a, attributes: [:])
    r.record("length", s.length)
    r.record("units", s.string.utf16.map { Int($0) })
    r.record("keys", s.attributes(at: 0, effectiveRange: nil).keys.map { $0.rawValue }.sorted())
    r.record("same", (s.attribute(.attachment, at: 0, effectiveRange: nil) as? NSTextAttachment) === a)
    r.record("equalPlain", s.isEqual(to: NSAttributedString(attachment: a)))
}
