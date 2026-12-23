// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_negative_paragraphSpacing(_ r: Recorder) {
    let s = NSMutableParagraphStyle()
    s.paragraphSpacing = 6
    s.paragraphSpacing = -4.5
    r.record("afterPositive", s.paragraphSpacing)
    let fresh = NSMutableParagraphStyle()
    fresh.paragraphSpacing = -0.25
    r.record("fresh", fresh.paragraphSpacing)
}
