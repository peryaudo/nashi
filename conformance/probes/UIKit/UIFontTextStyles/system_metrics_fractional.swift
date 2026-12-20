// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_system_metrics_fractional(_ r: Recorder) {
    for size: CGFloat in [12.5, 17, 19] {
        let font = UIFont.systemFont(ofSize: size)
        r.record(String(Double(size)), [font.pointSize, font.ascender, font.descender, font.lineHeight, font.leading, font.capHeight, font.xHeight].map { Double($0) })
    }
}
