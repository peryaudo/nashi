// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_cedar_pigeon_passed_along(_ r: Recorder) {
    func compare(_ key: String, _ a: NSParagraphStyle, _ b: NSParagraphStyle) {
        r.record(key + ".isEqual", a.isEqual(b))
        r.record(key + ".reversed", b.isEqual(a))
        r.record(key + ".hashEqual", a.hash == b.hash)
    }
    let origin = NSMutableParagraphStyle()
    origin.tailIndent = -18
    origin.alignment = .center
    let left = NSMutableParagraphStyle()
    left.setParagraphStyle(origin)
    let right = NSMutableParagraphStyle()
    right.setParagraphStyle(left)
    compare("chain", left, right)
    compare("frozen", right.copy() as! NSParagraphStyle, right)
    left.minimumLineHeight = 14
    origin.minimumLineHeight = 14
    compare("edited", left, origin)
}
