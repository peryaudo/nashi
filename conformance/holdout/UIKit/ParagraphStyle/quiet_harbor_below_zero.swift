// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_quiet_harbor_below_zero(_ r: Recorder) {
    let s = NSMutableParagraphStyle()
    s.paragraphSpacing = -13
    r.record("paragraphSpacing", s.paragraphSpacing)
    s.headIndent = -250
    r.record("headIndent", s.headIndent)
}
