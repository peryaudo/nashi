// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_system_xheight_custom_transition(_ r: Recorder) {
    let rawWeights: [CGFloat] = [-0.9, -0.65, -0.45, -0.15, 0.125, 0.25, 0.35, 0.5, 0.7, 0.8, 0.9]
    for size: CGFloat in [20, 22, 24, 28] {
        for raw in rawWeights {
            let font = UIFont.systemFont(ofSize: size, weight: UIFont.Weight(rawValue: raw))
            r.record(String(Double(size)) + "." + String(Double(raw)), Double(font.xHeight))
        }
    }
}
