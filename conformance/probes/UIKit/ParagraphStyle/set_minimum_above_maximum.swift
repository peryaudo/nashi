// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_set_minimum_above_maximum(_ r: Recorder) {
    let s = NSMutableParagraphStyle()
    s.maximumLineHeight = 10
    s.minimumLineHeight = 25
    r.record("first.minimum", s.minimumLineHeight)
    r.record("first.maximum", s.maximumLineHeight)
    s.maximumLineHeight = 5
    r.record("second.minimum", s.minimumLineHeight)
    r.record("second.maximum", s.maximumLineHeight)
}
