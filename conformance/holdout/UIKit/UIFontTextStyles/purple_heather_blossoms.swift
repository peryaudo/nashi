// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_purple_heather_blossoms(_ r: Recorder) {
    for size: CGFloat in [16.5, 19.625, 25.5, 38] {
        let font = UIFont.systemFont(ofSize: size, weight: .thin)
        r.record(String(Double(size)), Double(font.xHeight))
    }
}
