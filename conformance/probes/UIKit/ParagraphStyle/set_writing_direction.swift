// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_set_writing_direction(_ r: Recorder) {
    let s = NSMutableParagraphStyle()
    for value in [NSWritingDirection.leftToRight, .rightToLeft, .natural] {
        s.baseWritingDirection = value
        r.record("direction.\(value.rawValue)", s.baseWritingDirection.rawValue)
        s.alignment = .natural
        r.record("alignment.\(value.rawValue)", s.alignment.rawValue)
    }
}
