// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_rustic_barn_doorway(_ r: Recorder) {
    for size: CGFloat in [14.25, 20.75, 27.25, 42] {
        let font = UIFont.systemFont(ofSize: size, weight: .regular)
        r.record(String(Double(size)), Double(font.xHeight))
    }
}
