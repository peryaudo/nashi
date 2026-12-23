// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_TextAttributes_linen_beacon_borrowed_shade(_ r: Recorder) {
    let shadow = NSShadow()
    shadow.shadowOffset = CGSize(width: 2, height: 2)
    let s = NSMutableAttributedString(string: "wxyz")
    s.setAttributes([.shadow: shadow], range: NSRange(location: 1, length: 2))
    let part = s.attributedSubstring(from: NSRange(location: 2, length: 2))
    shadow.shadowOffset = CGSize(width: -5, height: 0)
    let held = s.attribute(.shadow, at: 1, effectiveRange: nil) as? NSShadow
    r.record("same", held === shadow)
    r.record("offset", held?.shadowOffset)
    r.record("partOffset", (part.attribute(.shadow, at: 0, effectiveRange: nil) as? NSShadow)?.shadowOffset)
}
