// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_system_xheight_ultraLight_transition(_ r: Recorder) {
    for size: CGFloat in [19.25, 19.5, 19.75, 20, 20.25, 20.5, 21, 22, 23, 24, 25, 26, 27, 28] {
        let font = UIFont.systemFont(ofSize: size, weight: .ultraLight)
        r.record(String(Double(size)), Double(font.xHeight))
    }
}
