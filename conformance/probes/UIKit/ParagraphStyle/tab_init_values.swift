// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_tab_init_values(_ r: Recorder) {
    let alignments: [NSTextAlignment] = [.left, .center, .right, .justified, .natural]
    for (index, alignment) in alignments.enumerated() {
        let t = NSTextTab(textAlignment: alignment, location: CGFloat(index * 10) + 0.5, options: [:])
        r.record("\(index).alignment", t.alignment.rawValue)
        r.record("\(index).location", t.location)
        r.record("\(index).optionCount", t.options.count)
    }
    let negative = NSTextTab(textAlignment: .left, location: -12)
    r.record("negative.location", negative.location)
    r.record("negative.optionCount", negative.options.count)
}
