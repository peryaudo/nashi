// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_negative_minimumLineHeight(_ r: Recorder) {
    let s = NSMutableParagraphStyle()
    s.minimumLineHeight = 6
    s.minimumLineHeight = -4.5
    r.record("afterPositive", s.minimumLineHeight)
    let fresh = NSMutableParagraphStyle()
    fresh.minimumLineHeight = -0.25
    r.record("fresh", fresh.minimumLineHeight)
}
