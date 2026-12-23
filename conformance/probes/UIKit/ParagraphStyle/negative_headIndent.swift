// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_negative_headIndent(_ r: Recorder) {
    let s = NSMutableParagraphStyle()
    s.headIndent = 6
    s.headIndent = -4.5
    r.record("afterPositive", s.headIndent)
    let fresh = NSMutableParagraphStyle()
    fresh.headIndent = -0.25
    r.record("fresh", fresh.headIndent)
}
