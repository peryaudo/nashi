// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontMetrics_compile_UIFontMetrics_scaledValue_for_compatibleWith(_ r: Recorder) {
    let _: (UIFontMetrics, CGFloat, UITraitCollection?) -> CGFloat = { $0.scaledValue(for: $1, compatibleWith: $2) }
    r.record("compiled", true)
}
