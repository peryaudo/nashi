// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_negative_firstLineHeadIndent(_ r: Recorder) {
    let s = NSMutableParagraphStyle()
    s.firstLineHeadIndent = 6
    s.firstLineHeadIndent = -4.5
    r.record("afterPositive", s.firstLineHeadIndent)
    let fresh = NSMutableParagraphStyle()
    fresh.firstLineHeadIndent = -0.25
    r.record("fresh", fresh.firstLineHeadIndent)
}
