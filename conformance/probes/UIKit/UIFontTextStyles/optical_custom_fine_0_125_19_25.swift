// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_optical_custom_fine_0_125_19_25(_ r: Recorder) {
    let center: CGFloat = 0.125
    for offset in -8...8 {
        let raw = center + CGFloat(offset) / 10000
        let font = UIFont.systemFont(ofSize: 19.25, weight: UIFont.Weight(rawValue: raw))
        r.record(String(offset), [Double(raw), Double(font.xHeight), Double(font.xHeight / font.pointSize * 2048)])
    }
}
