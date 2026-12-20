// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_willow_creek_tributary(_ r: Recorder) {
    let original = UIFont.systemFont(ofSize: 11.5, weight: .medium)
    for size: CGFloat in [18.25, 23.5, 31.5] {
        let resized = original.withSize(size)
        let direct = UIFont.systemFont(ofSize: size, weight: .medium)
        r.record(String(Double(size)), [Double(resized.xHeight), Double(direct.xHeight)])
    }
}
