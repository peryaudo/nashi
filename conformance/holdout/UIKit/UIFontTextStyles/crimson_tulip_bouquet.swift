// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_crimson_tulip_bouquet(_ r: Recorder) {
    for size: CGFloat in [14.5, 19.875, 23.5, 37] {
        let font = UIFont.systemFont(ofSize: size, weight: UIFont.Weight(rawValue: 0.17))
        r.record(String(Double(size)), Double(font.xHeight))
    }
}
