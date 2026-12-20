// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_style_raw_roundtrip(_ r: Recorder) {
    let unknown = UIFont.TextStyle(rawValue: "Nashi.Unknown")
    r.record("unknown", unknown.rawValue)
    r.record("body", UIFont.TextStyle(rawValue: UIFont.TextStyle.body.rawValue) == .body)
}
