// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_TextAttributes_adjacent_equal_shadow_ranges(_ r: Recorder) {
    let first = NSShadow()
    let second = NSShadow()
    first.shadowBlurRadius = 2
    second.shadowBlurRadius = 2
    let s = NSMutableAttributedString(string: "abcdef")
    s.addAttribute(.shadow, value: first, range: NSRange(location: 0, length: 3))
    s.addAttribute(.shadow, value: second, range: NSRange(location: 3, length: 3))
    var effective = NSRange()
    _ = s.attribute(.shadow, at: 1, effectiveRange: &effective)
    r.record("effective", [effective.location, effective.length])
    var longest = NSRange()
    _ = s.attribute(.shadow, at: 1, longestEffectiveRange: &longest,
                    in: NSRange(location: 0, length: 6))
    r.record("longest", [longest.location, longest.length])
    r.record("firstAtEnd", (s.attribute(.shadow, at: 4, effectiveRange: nil) as? NSShadow) === first)
}
