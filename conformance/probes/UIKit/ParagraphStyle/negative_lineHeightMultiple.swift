// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_negative_lineHeightMultiple(_ r: Recorder) {
    let s = NSMutableParagraphStyle()
    s.lineHeightMultiple = 6
    s.lineHeightMultiple = -4.5
    r.record("afterPositive", s.lineHeightMultiple)
    let fresh = NSMutableParagraphStyle()
    fresh.lineHeightMultiple = -0.25
    r.record("fresh", fresh.lineHeightMultiple)
}
