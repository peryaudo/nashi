// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_TextAttributes_compile_Key_rendering(_ r: Recorder) {
    let keys: [NSAttributedString.Key] = [
        .backgroundColor,
        .baselineOffset,
        .foregroundColor,
        .kern,
        .ligature,
        .paragraphStyle,
        .strikethroughColor,
        .strikethroughStyle,
        .strokeColor,
        .strokeWidth,
        .tracking,
        .underlineColor,
        .underlineStyle,
        .writingDirection,
    ]
    _ = keys
    r.record("compiled", true)
}
