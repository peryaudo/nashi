// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_line_break_strategy_set_operations(_ r: Recorder) {
    typealias S = NSParagraphStyle.LineBreakStrategy
    let empty: S = []
    r.record("emptyRaw", empty.rawValue)
    r.record("emptyIsEmpty", empty.isEmpty)
    var s: S = [.pushOut]
    r.record("inserted", s.insert(.hangulWordPriority).inserted)
    r.record("insertedRaw", s.rawValue)
    s.remove(.pushOut)
    r.record("removedRaw", s.rawValue)
    r.record("customRaw", S(rawValue: 0x40).rawValue)
    r.record("customUnion", S(rawValue: 0x40).union(.pushOut).rawValue)
}
