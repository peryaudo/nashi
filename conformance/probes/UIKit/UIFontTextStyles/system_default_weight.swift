// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontTextStyles_system_default_weight(_ r: Recorder) {
    for size: CGFloat in [9, 17, 28] {
        r.record(String(Double(size)), UIFont.systemFont(ofSize: size) == UIFont.systemFont(ofSize: size, weight: .regular))
    }
}
