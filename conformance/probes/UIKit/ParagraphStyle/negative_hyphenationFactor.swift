// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_negative_hyphenationFactor(_ r: Recorder) {
    let s = NSMutableParagraphStyle()
    s.hyphenationFactor = 0.5
    s.hyphenationFactor = -0.5
    r.record("negative", s.hyphenationFactor)
}
