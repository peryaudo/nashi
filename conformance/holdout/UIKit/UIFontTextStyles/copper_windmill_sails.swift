// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_copper_windmill_sails(_ r: Recorder) {
    let weight = UIFont.Weight(rawValue: 0.42)
    let original = UIFont.systemFont(ofSize: 36, weight: weight)
    for size: CGFloat in [13.5, 21.5, 27.5] {
        let resized = original.withSize(size)
        let direct = UIFont.systemFont(ofSize: size, weight: weight)
        r.record(String(Double(size)), [Double(resized.xHeight), Double(direct.xHeight)])
    }
}
