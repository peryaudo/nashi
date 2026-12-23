// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_negative_maximumLineHeight(_ r: Recorder) {
    let s = NSMutableParagraphStyle()
    s.maximumLineHeight = 6
    s.maximumLineHeight = -4.5
    r.record("afterPositive", s.maximumLineHeight)
    let fresh = NSMutableParagraphStyle()
    fresh.maximumLineHeight = -0.25
    r.record("fresh", fresh.maximumLineHeight)
}
