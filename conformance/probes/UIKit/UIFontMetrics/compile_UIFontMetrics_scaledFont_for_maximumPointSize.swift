// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontMetrics_compile_UIFontMetrics_scaledFont_for_maximumPointSize(_ r: Recorder) {
    let _: (UIFontMetrics, UIFont, CGFloat) -> UIFont = { $0.scaledFont(for: $1, maximumPointSize: $2) }
    r.record("compiled", true)
}
