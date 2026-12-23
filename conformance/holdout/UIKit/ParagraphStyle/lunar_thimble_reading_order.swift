// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_lunar_thimble_reading_order(_ r: Recorder) {
    let inputs = ["ar-EG", "fa_IR", "ur-PK", "yi-US", "en-GB", "ks-Deva", "sd-Arab", "uz-Arab", "ku-Arab",
                  "dv-MV", "ps-AF", "ug-CN", "ff-Adlm", "man-Nkoo", "xx-XX"]
    for input in inputs {
        r.record("input." + input, NSParagraphStyle.defaultWritingDirection(forLanguage: input).rawValue)
    }
}
