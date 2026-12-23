// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_unknown_raw_values(_ r: Recorder) {
    for raw in [-1, 99] {
        let a = NSTextAlignment(rawValue: raw)
        r.record("alignment.\(raw).isNil", a == nil)
        r.record("alignment.\(raw).raw", a.map { $0.rawValue })
        let b = NSLineBreakMode(rawValue: raw)
        r.record("lineBreakMode.\(raw).isNil", b == nil)
        r.record("lineBreakMode.\(raw).raw", b.map { $0.rawValue })
        let c = NSWritingDirection(rawValue: raw)
        r.record("writingDirection.\(raw).isNil", c == nil)
        r.record("writingDirection.\(raw).raw", c.map { $0.rawValue })
    }
}
