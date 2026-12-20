// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_sandstone_desert_arch(_ r: Recorder) {
    let original = UIFont.systemFont(ofSize: 15, weight: .thin)
    for size: CGFloat in [19.625, 22.75, 36] {
        let resized = original.withSize(size)
        let direct = UIFont.systemFont(ofSize: size, weight: .thin)
        r.record(String(Double(size)), [Double(resized.xHeight), Double(direct.xHeight)])
    }
}
