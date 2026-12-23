// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_rusty_meadow_stray_numbers(_ r: Recorder) {
    for raw in [5, 6, 42] {
        let a = NSTextAlignment(rawValue: raw)
        r.record("alignment.\(raw)", a.map { $0.rawValue })
        let b = NSLineBreakMode(rawValue: raw)
        r.record("lineBreakMode.\(raw)", b.map { $0.rawValue })
        let c = NSWritingDirection(rawValue: raw)
        r.record("writingDirection.\(raw)", c.map { $0.rawValue })
    }
    r.record("minusTwo", NSWritingDirection(rawValue: -2).map { $0.rawValue })
}
