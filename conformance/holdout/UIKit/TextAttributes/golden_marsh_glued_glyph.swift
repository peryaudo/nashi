// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_TextAttributes_golden_marsh_glued_glyph(_ r: Recorder) {
    let a = NSTextAttachment()
    a.bounds = CGRect(x: 0, y: 0, width: 12, height: 9)
    let s = NSAttributedString(attachment: a, attributes: [.underlineStyle: 1, .textItemTag: "marker"])
    let text = NSMutableAttributedString(string: "no")
    text.insert(s, at: 1)
    r.record("units", text.string.utf16.map { Int($0) })
    r.record("keys", text.attributes(at: 1, effectiveRange: nil).keys.map { $0.rawValue }.sorted())
    r.record("same", (text.attribute(.attachment, at: 1, effectiveRange: nil) as? NSTextAttachment) === a)
    r.record("tag", text.attribute(.textItemTag, at: 1, effectiveRange: nil) as? String)
}
