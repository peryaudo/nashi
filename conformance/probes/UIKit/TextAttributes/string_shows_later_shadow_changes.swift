// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_TextAttributes_string_shows_later_shadow_changes(_ r: Recorder) {
    let shadow = NSShadow()
    shadow.shadowBlurRadius = 1
    let s = NSMutableAttributedString(string: "abcd", attributes: [.shadow: shadow])
    let copy = s.copy() as! NSAttributedString
    let mutable = s.mutableCopy() as! NSMutableAttributedString
    let part = s.attributedSubstring(from: NSRange(location: 1, length: 2))
    shadow.shadowBlurRadius = 8
    for (name, string) in [("original", s), ("copy", copy), ("mutableCopy", mutable), ("part", part)] {
        let held = string.attribute(.shadow, at: 0, effectiveRange: nil) as? NSShadow
        r.record(name, held?.shadowBlurRadius)
        r.record("\(name).same", held === shadow)
    }
}
