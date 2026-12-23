// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_set_infinity(_ r: Recorder) {
    let s = NSMutableParagraphStyle()
    s.firstLineHeadIndent = .infinity
    r.record("firstLineHeadIndent", s.firstLineHeadIndent)
    s.headIndent = .infinity
    r.record("headIndent", s.headIndent)
    s.tailIndent = .infinity
    r.record("tailIndent", s.tailIndent)
    s.lineHeightMultiple = .infinity
    r.record("lineHeightMultiple", s.lineHeightMultiple)
    s.maximumLineHeight = .infinity
    r.record("maximumLineHeight", s.maximumLineHeight)
    s.minimumLineHeight = .infinity
    r.record("minimumLineHeight", s.minimumLineHeight)
    s.lineSpacing = .infinity
    r.record("lineSpacing", s.lineSpacing)
    s.paragraphSpacing = .infinity
    r.record("paragraphSpacing", s.paragraphSpacing)
    s.paragraphSpacingBefore = .infinity
    r.record("paragraphSpacingBefore", s.paragraphSpacingBefore)
    s.defaultTabInterval = .infinity
    r.record("defaultTabInterval", s.defaultTabInterval)
    s.hyphenationFactor = .infinity
    r.record("hyphenationFactor", s.hyphenationFactor)
}
