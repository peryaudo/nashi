// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_granite_orchard_twin_ledgers(_ r: Recorder) {
    func build(_ spacing: CGFloat, _ flag: Bool) -> NSMutableParagraphStyle {
        let s = NSMutableParagraphStyle()
        s.paragraphSpacingBefore = spacing
        s.allowsDefaultTighteningForTruncation = flag
        return s
    }
    let base = build(6.5, true)
    let others = [build(6.5, true), build(6.25, true), build(6.5, false)]
    for (index, other) in others.enumerated() {
        r.record("\(index).equal", base == other)
        r.record("\(index).hashEqual", base.hash == other.hash)
    }
    let frozen = base.copy() as! NSParagraphStyle
    r.record("frozenEqual", frozen.isEqual(base))
    r.record("uniqueCount", Set<NSParagraphStyle>(others + [frozen]).count)
}
