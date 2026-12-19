// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIImageView_compile_UIImageView_adjustsImageSizeForAccessibilityContentSizeCategory(_ r: Recorder) {
    let _: (UIImageView) -> Bool = { $0.adjustsImageSizeForAccessibilityContentSizeCategory }
    let _: (UIImageView, Bool) -> Void = { $0.adjustsImageSizeForAccessibilityContentSizeCategory = $1 }
    r.record("compiled", true)
}
