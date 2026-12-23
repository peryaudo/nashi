// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontMetrics_compile_UIFontMetrics_scaledValue_for(_ r: Recorder) {
    let _: (UIFontMetrics, CGFloat) -> CGFloat = { $0.scaledValue(for: $1) }
    r.record("compiled", true)
}
