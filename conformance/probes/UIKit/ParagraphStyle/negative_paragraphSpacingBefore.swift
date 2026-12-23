// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_negative_paragraphSpacingBefore(_ r: Recorder) {
    let s = NSMutableParagraphStyle()
    s.paragraphSpacingBefore = 6
    s.paragraphSpacingBefore = -4.5
    r.record("afterPositive", s.paragraphSpacingBefore)
    let fresh = NSMutableParagraphStyle()
    fresh.paragraphSpacingBefore = -0.25
    r.record("fresh", fresh.paragraphSpacingBefore)
}
