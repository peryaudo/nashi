// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_granite_waterfall_cascade(_ r: Recorder) {
    for size: CGFloat in [15.5, 20.125, 26.5, 55] {
        let font = UIFont.systemFont(ofSize: size, weight: UIFont.Weight.heavy)
        r.record(String(Double(size)), Double(font.xHeight))
    }
}
