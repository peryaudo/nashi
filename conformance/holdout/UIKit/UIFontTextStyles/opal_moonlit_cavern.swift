// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_opal_moonlit_cavern(_ r: Recorder) {
    for size: CGFloat in [12.25, 19.375, 23.25, 43] {
        let font = UIFont.systemFont(ofSize: size, weight: .medium)
        r.record(String(Double(size)), Double(font.xHeight))
    }
}
