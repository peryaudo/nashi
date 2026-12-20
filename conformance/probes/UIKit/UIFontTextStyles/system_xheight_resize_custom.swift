// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_system_xheight_resize_custom(_ r: Recorder) {
    for raw: CGFloat in [-0.55, 0.125, 0.35, 0.8] {
        let weight = UIFont.Weight(rawValue: raw)
        for start: CGFloat in [14, 32] {
            let original = UIFont.systemFont(ofSize: start, weight: weight)
            for size: CGFloat in [17, 20, 28] {
                let resized = original.withSize(size)
                let direct = UIFont.systemFont(ofSize: size, weight: weight)
                let key = String(Double(raw)) + "." + String(Double(start)) + "." + String(Double(size))
                r.record(key, [Double(resized.xHeight), Double(direct.xHeight)])
            }
        }
    }
}
