// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_weight_ordering(_ r: Recorder) {
    let values: [UIFont.Weight] = [.ultraLight, .thin, .light, .regular, .medium, .semibold, .bold, .heavy, .black]
    r.record("order", values.map { a in values.map { b in a < b } })
    let custom = UIFont.Weight(rawValue: 0.125)
    r.record("custom", custom == UIFont.Weight(0.125))
    r.record("raw", Double(custom.rawValue))
}
