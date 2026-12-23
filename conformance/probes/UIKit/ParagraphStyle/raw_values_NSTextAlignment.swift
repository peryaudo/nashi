// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_raw_values_NSTextAlignment(_ r: Recorder) {
    r.record("left", NSTextAlignment.left.rawValue)
    r.record("center", NSTextAlignment.center.rawValue)
    r.record("right", NSTextAlignment.right.rawValue)
    r.record("justified", NSTextAlignment.justified.rawValue)
    r.record("natural", NSTextAlignment.natural.rawValue)
    r.record("fromOne", NSTextAlignment(rawValue: 1) == NSTextAlignment.center)
}
