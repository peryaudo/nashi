// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import Foundation
import ProbeKit

func probe_UIKit_UIColor_equality_nan_self(_ r: Recorder) {
    let color = UIColor(red: .nan, green: 0.4, blue: 0.6, alpha: 0.7)
    r.record("equal", color == color)
    r.record("isEqual", color.isEqual(color))
}
