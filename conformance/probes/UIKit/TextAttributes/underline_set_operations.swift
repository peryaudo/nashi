// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_TextAttributes_underline_set_operations(_ r: Recorder) {
    var style: NSUnderlineStyle = [.single, .patternDash]
    r.record("intersection", style.intersection([.thick, .patternDot]).rawValue)
    r.record("symmetric", style.symmetricDifference([.single, .byWord]).rawValue)
    r.record("subtracting", style.subtracting(.single).rawValue)
    let inserted = style.insert(.thick)
    r.record("inserted", inserted.inserted)
    r.record("memberAfterInsert", inserted.memberAfterInsert.rawValue)
    r.record("removed", style.remove(.patternDash)?.rawValue)
    r.record("result", style.rawValue)
    r.record("isEmpty", NSUnderlineStyle().isEmpty)
}
