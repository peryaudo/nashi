// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_system_xheight_ultraLight_lower(_ r: Recorder) {
    for size: CGFloat in [8, 10, 12, 12.5, 13, 14, 15, 16, 17, 18, 18.5, 19] {
        let font = UIFont.systemFont(ofSize: size, weight: .ultraLight)
        r.record(String(Double(size)), Double(font.xHeight))
    }
}
