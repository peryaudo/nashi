// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_negative_defaultTabInterval(_ r: Recorder) {
    let s = NSMutableParagraphStyle()
    s.defaultTabInterval = 6
    s.defaultTabInterval = -4.5
    r.record("afterPositive", s.defaultTabInterval)
    let fresh = NSMutableParagraphStyle()
    fresh.defaultTabInterval = -0.25
    r.record("fresh", fresh.defaultTabInterval)
}
