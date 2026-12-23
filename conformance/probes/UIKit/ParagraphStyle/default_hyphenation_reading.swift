// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_default_hyphenation_reading(_ r: Recorder) {
    for stored: Float in [0, 0.5, -0.0, -0.5, .nan] {
        let s = NSMutableParagraphStyle()
        s.hyphenationFactor = stored
        r.record("\(stored).off", s.hyphenationFactor)
        s.usesDefaultHyphenation = true
        r.record("\(stored).on", s.hyphenationFactor)
        if !stored.isNaN {
            r.record("\(stored).onSignMinus", s.hyphenationFactor.sign == .minus)
        }
        s.usesDefaultHyphenation = false
        r.record("\(stored).offAgain", s.hyphenationFactor)
    }
}
