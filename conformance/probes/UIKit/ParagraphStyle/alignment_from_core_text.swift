// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import CoreText
import ProbeKit

func probe_UIKit_ParagraphStyle_alignment_from_core_text(_ r: Recorder) {
    let inputs: [(String, CTTextAlignment)] = [
        ("left", .left), ("right", .right), ("center", .center),
        ("justified", .justified), ("natural", .natural)
    ]
    for (name, value) in inputs {
        r.record(name, NSTextAlignment(value).rawValue)
    }
}
