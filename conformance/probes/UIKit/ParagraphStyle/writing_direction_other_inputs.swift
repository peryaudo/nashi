// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_writing_direction_other_inputs(_ r: Recorder) {
    let inputs = ["", "zz", "qqq", "he-IL", "en_US", "ar_SA", "az-Arab", "az-Latn", "pa-Arab", "pa-Guru",
                  "en-Arab", "ar-Latn", "AR", "He", "iw", "ji", "in", "sh", "ckb", "syr"]
    for input in inputs {
        r.record("input." + input, NSParagraphStyle.defaultWritingDirection(forLanguage: input).rawValue)
    }
}
