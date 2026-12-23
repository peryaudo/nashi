// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_replaced_style_equality(_ r: Recorder) {
    func compare(_ key: String, _ a: NSParagraphStyle, _ b: NSParagraphStyle) {
        r.record(key + ".isEqual", a.isEqual(b))
        r.record(key + ".reversed", b.isEqual(a))
        r.record(key + ".hashEqual", a.hash == b.hash)
    }
    func built() -> NSMutableParagraphStyle {
        let s = NSMutableParagraphStyle()
        s.headIndent = 6
        s.lineSpacing = 3
        return s
    }
    func replaced(from source: NSParagraphStyle) -> NSMutableParagraphStyle {
        let s = NSMutableParagraphStyle()
        s.setParagraphStyle(source)
        return s
    }
    let source = built()
    let first = replaced(from: source)
    let second = replaced(from: source)
    compare("twoFromOneSource", first, second)
    compare("receiverAndSource", first, source)
    let again = replaced(from: first)
    compare("fromReplaced.againstItsSource", again, first)
    compare("fromReplaced.againstOriginal", again, source)
    compare("replacedAndCopy", first, first.copy() as! NSParagraphStyle)
    compare("replacedAndMutableCopy", first, first.mutableCopy() as! NSMutableParagraphStyle)
    let own = built()
    own.setParagraphStyle(own)
    compare("selfReplacedAndUntouched", own, built())
    let fromDefault = replaced(from: NSParagraphStyle.default)
    compare("fromDefault.againstDefault", fromDefault, NSParagraphStyle.default)
    compare("fromDefault.againstFresh", fromDefault, NSMutableParagraphStyle())
    first.paragraphSpacing = 8
    source.paragraphSpacing = 8
    compare("afterSameSetterOnBoth", first, source)
    second.headIndent = 1
    second.headIndent = 6
    compare("afterSetterAndRestore", second, built())
}
