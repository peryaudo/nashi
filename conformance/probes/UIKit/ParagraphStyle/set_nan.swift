// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_set_nan(_ r: Recorder) {
    let s = NSMutableParagraphStyle()
    s.firstLineHeadIndent = .nan
    r.record("firstLineHeadIndent", s.firstLineHeadIndent)
    s.headIndent = .nan
    r.record("headIndent", s.headIndent)
    s.tailIndent = .nan
    r.record("tailIndent", s.tailIndent)
    s.lineHeightMultiple = .nan
    r.record("lineHeightMultiple", s.lineHeightMultiple)
    s.maximumLineHeight = .nan
    r.record("maximumLineHeight", s.maximumLineHeight)
    s.minimumLineHeight = .nan
    r.record("minimumLineHeight", s.minimumLineHeight)
    s.lineSpacing = .nan
    r.record("lineSpacing", s.lineSpacing)
    s.paragraphSpacing = .nan
    r.record("paragraphSpacing", s.paragraphSpacing)
    s.paragraphSpacingBefore = .nan
    r.record("paragraphSpacingBefore", s.paragraphSpacingBefore)
    s.defaultTabInterval = .nan
    r.record("defaultTabInterval", s.defaultTabInterval)
    s.hyphenationFactor = .nan
    r.record("hyphenationFactor", s.hyphenationFactor)
}
