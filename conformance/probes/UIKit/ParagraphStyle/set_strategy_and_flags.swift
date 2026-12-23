// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_set_strategy_and_flags(_ r: Recorder) {
    let s = NSMutableParagraphStyle()
    s.lineBreakStrategy = [.pushOut, .hangulWordPriority]
    r.record("strategy.both", s.lineBreakStrategy.rawValue)
    s.lineBreakStrategy = NSParagraphStyle.LineBreakStrategy(rawValue: 0x40)
    r.record("strategy.custom", s.lineBreakStrategy.rawValue)
    s.lineBreakStrategy = []
    r.record("strategy.empty", s.lineBreakStrategy.rawValue)
    for flag in [true, false] {
        s.usesDefaultHyphenation = flag
        r.record("usesDefaultHyphenation.\(flag)", s.usesDefaultHyphenation)
        s.allowsDefaultTighteningForTruncation = flag
        r.record("tightening.\(flag)", s.allowsDefaultTighteningForTruncation)
    }
}
