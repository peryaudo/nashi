// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_negative_tailIndent(_ r: Recorder) {
    let s = NSMutableParagraphStyle()
    s.tailIndent = 6
    s.tailIndent = -4.5
    r.record("afterPositive", s.tailIndent)
    let fresh = NSMutableParagraphStyle()
    fresh.tailIndent = -0.25
    r.record("fresh", fresh.tailIndent)
}
