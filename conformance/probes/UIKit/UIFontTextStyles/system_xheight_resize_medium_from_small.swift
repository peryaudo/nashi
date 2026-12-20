// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_system_xheight_resize_medium_from_small(_ r: Recorder) {
    let original = UIFont.systemFont(ofSize: 12.5, weight: .medium)
    for size: CGFloat in [17, 19, 20, 24, 28, 34] {
        let resized = original.withSize(size)
        let direct = UIFont.systemFont(ofSize: size, weight: .medium)
        r.record(String(Double(size)), [Double(resized.xHeight), Double(direct.xHeight)])
    }
}
