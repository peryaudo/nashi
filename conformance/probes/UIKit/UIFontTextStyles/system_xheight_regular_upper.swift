// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_system_xheight_regular_upper(_ r: Recorder) {
    for size: CGFloat in [29, 30, 31, 32, 33, 34, 36, 40, 48, 64, 100] {
        let font = UIFont.systemFont(ofSize: size, weight: .regular)
        r.record(String(Double(size)), Double(font.xHeight))
    }
}
