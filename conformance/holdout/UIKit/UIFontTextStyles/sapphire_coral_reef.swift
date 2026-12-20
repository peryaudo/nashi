// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_sapphire_coral_reef(_ r: Recorder) {
    for size: CGFloat in [15.25, 20.625, 29.5, 60] {
        let font = UIFont.systemFont(ofSize: size, weight: .black)
        r.record(String(Double(size)), Double(font.xHeight))
    }
}
