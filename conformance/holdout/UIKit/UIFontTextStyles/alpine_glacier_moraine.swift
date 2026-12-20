// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_alpine_glacier_moraine(_ r: Recorder) {
    for size: CGFloat in [10.5, 18.75, 24.5, 39] {
        let font = UIFont.systemFont(ofSize: size, weight: .bold)
        r.record(String(Double(size)), Double(font.xHeight))
    }
}
