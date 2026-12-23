// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_negative_lineSpacing(_ r: Recorder) {
    let s = NSMutableParagraphStyle()
    s.lineSpacing = 6
    s.lineSpacing = -4.5
    r.record("afterPositive", s.lineSpacing)
    let fresh = NSMutableParagraphStyle()
    fresh.lineSpacing = -0.25
    r.record("fresh", fresh.lineSpacing)
}
