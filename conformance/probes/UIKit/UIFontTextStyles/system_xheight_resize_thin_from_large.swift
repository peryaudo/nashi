// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_system_xheight_resize_thin_from_large(_ r: Recorder) {
    let original = UIFont.systemFont(ofSize: 34, weight: .thin)
    for size: CGFloat in [12.5, 17, 19, 20, 24, 28] {
        let resized = original.withSize(size)
        let direct = UIFont.systemFont(ofSize: size, weight: .thin)
        r.record(String(Double(size)), [Double(resized.xHeight), Double(direct.xHeight)])
    }
}
