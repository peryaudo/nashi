// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

func probe_UIKit_ParagraphStyle_raw_values_NSLineBreakMode(_ r: Recorder) {
    r.record("byWordWrapping", NSLineBreakMode.byWordWrapping.rawValue)
    r.record("byCharWrapping", NSLineBreakMode.byCharWrapping.rawValue)
    r.record("byClipping", NSLineBreakMode.byClipping.rawValue)
    r.record("byTruncatingHead", NSLineBreakMode.byTruncatingHead.rawValue)
    r.record("byTruncatingTail", NSLineBreakMode.byTruncatingTail.rawValue)
    r.record("byTruncatingMiddle", NSLineBreakMode.byTruncatingMiddle.rawValue)
    r.record("fromOne", NSLineBreakMode(rawValue: 1) == NSLineBreakMode.byCharWrapping)
}
