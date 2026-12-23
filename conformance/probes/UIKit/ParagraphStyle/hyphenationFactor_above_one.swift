// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_hyphenationFactor_above_one(_ r: Recorder) {
    let s = NSMutableParagraphStyle()
    s.hyphenationFactor = 1
    r.record("one", s.hyphenationFactor)
    s.hyphenationFactor = 2.5
    r.record("above", s.hyphenationFactor)
}
