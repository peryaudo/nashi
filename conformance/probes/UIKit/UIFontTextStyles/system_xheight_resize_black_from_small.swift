// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_system_xheight_resize_black_from_small(_ r: Recorder) {
    let original = UIFont.systemFont(ofSize: 12.5, weight: .black)
    for size: CGFloat in [17, 19, 20, 24, 28, 34] {
        let resized = original.withSize(size)
        let direct = UIFont.systemFont(ofSize: size, weight: .black)
        r.record(String(Double(size)), [Double(resized.xHeight), Double(direct.xHeight)])
    }
}
