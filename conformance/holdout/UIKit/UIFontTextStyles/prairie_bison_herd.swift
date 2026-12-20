// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_prairie_bison_herd(_ r: Recorder) {
    let original = UIFont.systemFont(ofSize: 40, weight: .black)
    for size: CGFloat in [13.75, 20.75, 25.5] {
        let resized = original.withSize(size)
        let direct = UIFont.systemFont(ofSize: size, weight: .black)
        r.record(String(Double(size)), [Double(resized.xHeight), Double(direct.xHeight)])
    }
}
