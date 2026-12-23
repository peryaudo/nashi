// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_set_alignment_and_line_break(_ r: Recorder) {
    let s = NSMutableParagraphStyle()
    for value in [NSTextAlignment.left, .center, .right, .justified, .natural] {
        s.alignment = value
        r.record("alignment.\(value.rawValue)", s.alignment.rawValue)
    }
    let modes: [NSLineBreakMode] = [.byWordWrapping, .byCharWrapping, .byClipping,
                                    .byTruncatingHead, .byTruncatingTail, .byTruncatingMiddle]
    for mode in modes {
        s.lineBreakMode = mode
        r.record("lineBreakMode.\(mode.rawValue)", s.lineBreakMode.rawValue)
    }
}
