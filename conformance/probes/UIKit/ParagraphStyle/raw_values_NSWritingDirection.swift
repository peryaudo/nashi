// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_raw_values_NSWritingDirection(_ r: Recorder) {
    r.record("natural", NSWritingDirection.natural.rawValue)
    r.record("leftToRight", NSWritingDirection.leftToRight.rawValue)
    r.record("rightToLeft", NSWritingDirection.rightToLeft.rawValue)
    r.record("fromOne", NSWritingDirection(rawValue: 1) == NSWritingDirection.leftToRight)
}
