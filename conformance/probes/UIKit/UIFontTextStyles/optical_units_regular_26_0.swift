// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_optical_units_regular_26_0(_ r: Recorder) {
    let center: CGFloat = 26.0
    for offset in -8...8 {
        let size = center + CGFloat(offset) / 32
        let font = UIFont.systemFont(ofSize: size, weight: .regular)
        r.record(String(Double(size)), [Double(font.xHeight), Double(font.xHeight / font.pointSize * 2048)])
    }
}
