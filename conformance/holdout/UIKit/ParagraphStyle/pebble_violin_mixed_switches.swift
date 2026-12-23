// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_pebble_violin_mixed_switches(_ r: Recorder) {
    typealias S = NSParagraphStyle.LineBreakStrategy
    let s = NSMutableParagraphStyle()
    s.lineBreakStrategy = S.standard.intersection(.hangulWordPriority)
    r.record("intersection", s.lineBreakStrategy.rawValue)
    s.lineBreakStrategy = S.standard.symmetricDifference(.pushOut)
    r.record("difference", s.lineBreakStrategy.rawValue)
    s.lineBreakStrategy = S(rawValue: 0x105)
    r.record("custom", s.lineBreakStrategy.rawValue)
    r.record("custom.containsPushOut", s.lineBreakStrategy.contains(.pushOut))
}
