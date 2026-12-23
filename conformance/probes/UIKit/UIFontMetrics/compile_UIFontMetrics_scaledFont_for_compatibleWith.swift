// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontMetrics_compile_UIFontMetrics_scaledFont_for_compatibleWith(_ r: Recorder) {
    let _: (UIFontMetrics, UIFont, UITraitCollection?) -> UIFont = { $0.scaledFont(for: $1, compatibleWith: $2) }
    r.record("compiled", true)
}
