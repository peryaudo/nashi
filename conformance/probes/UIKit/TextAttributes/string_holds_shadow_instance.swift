// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_TextAttributes_string_holds_shadow_instance(_ r: Recorder) {
    let shadow = NSShadow()
    let added = NSMutableAttributedString(string: "abc")
    added.addAttribute(.shadow, value: shadow, range: NSRange(location: 0, length: 3))
    let made = NSAttributedString(string: "abc", attributes: [.shadow: shadow])
    r.record("added", (added.attribute(.shadow, at: 1, effectiveRange: nil) as? NSShadow) === shadow)
    r.record("made", (made.attribute(.shadow, at: 1, effectiveRange: nil) as? NSShadow) === shadow)
}
