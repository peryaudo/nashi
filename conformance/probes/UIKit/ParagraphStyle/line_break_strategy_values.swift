// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_line_break_strategy_values(_ r: Recorder) {
    typealias S = NSParagraphStyle.LineBreakStrategy
    r.record("pushOut", S.pushOut.rawValue)
    r.record("hangulWordPriority", S.hangulWordPriority.rawValue)
    r.record("standard", S.standard.rawValue)
    r.record("standardIsUnion", S.standard == S.pushOut.union(.hangulWordPriority))
    r.record("standardContainsPushOut", S.standard.contains(.pushOut))
    r.record("standardContainsHangul", S.standard.contains(.hangulWordPriority))
}
