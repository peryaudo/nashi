// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_frosty_atlas_hidden_hyphens(_ r: Recorder) {
    let s = NSMutableParagraphStyle()
    s.usesDefaultHyphenation = true
    r.record("untouched", s.hyphenationFactor)
    s.hyphenationFactor = 0.875
    r.record("stored", s.hyphenationFactor)
    let c = s.copy() as! NSParagraphStyle
    r.record("copy", c.hyphenationFactor)
    s.hyphenationFactor = 0
    r.record("reset", s.hyphenationFactor)
}
