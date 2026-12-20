// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_scarlet_robin_nest(_ r: Recorder) {
    for size: CGFloat in [17.5, 21.25, 28.5, 50] {
        let font = UIFont.systemFont(ofSize: size, weight: .semibold)
        r.record(String(Double(size)), Double(font.xHeight))
    }
}
