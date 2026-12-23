// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_TextAttributes_string_holds_attachment_instance(_ r: Recorder) {
    let a = NSTextAttachment()
    let s = NSMutableAttributedString(string: "x", attributes: [.attachment: a])
    let copy = s.copy() as! NSAttributedString
    a.bounds = CGRect(x: 1, y: 2, width: 3, height: 4)
    for (name, string) in [("original", s), ("copy", copy)] {
        let held = string.attribute(.attachment, at: 0, effectiveRange: nil) as? NSTextAttachment
        r.record(name, held?.bounds)
        r.record("\(name).same", held === a)
    }
}
