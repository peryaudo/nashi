// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_TextAttributes_mossy_kettle_neighbor_shades(_ r: Recorder) {
    let first = NSShadow()
    let second = NSShadow()
    second.shadowColor = UIColor.red
    let third = NSShadow()
    let s = NSMutableAttributedString(string: "123456789")
    s.addAttribute(.shadow, value: first, range: NSRange(location: 1, length: 2))
    s.addAttribute(.shadow, value: third, range: NSRange(location: 3, length: 4))
    s.addAttribute(.shadow, value: second, range: NSRange(location: 7, length: 1))
    var longest = NSRange()
    _ = s.attribute(.shadow, at: 4, longestEffectiveRange: &longest,
                    in: NSRange(location: 0, length: 9))
    r.record("longest", [longest.location, longest.length])
    let other = NSAttributedString(string: "1", attributes: [.shadow: NSShadow()])
    let mine = NSAttributedString(string: "1", attributes: [.shadow: NSShadow()])
    r.record("twinsEqual", other.isEqual(to: mine))
}
