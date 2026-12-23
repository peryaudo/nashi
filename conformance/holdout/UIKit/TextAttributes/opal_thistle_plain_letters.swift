// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_TextAttributes_opal_thistle_plain_letters(_ r: Recorder) {
    let a = NSTextAttachment()
    let s = NSMutableAttributedString(string: "hello")
    s.addAttribute(.attachment, value: a, range: NSRange(location: 2, length: 1))
    s.replaceCharacters(in: NSRange(location: 2, length: 1), with: "LL")
    var found: [Int] = []
    for index in 0..<s.length where s.attribute(.attachment, at: index, effectiveRange: nil) != nil {
        found.append(index)
    }
    r.record("string", s.string)
    r.record("indexes", found)
}
