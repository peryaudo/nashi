// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_amber_lighthouse_beacon(_ r: Recorder) {
    for size: CGFloat in [13.5, 19.125, 21.5, 35] {
        let font = UIFont.systemFont(ofSize: size, weight: UIFont.Weight.light)
        r.record(String(Double(size)), Double(font.xHeight))
    }
}
