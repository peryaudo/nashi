// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontMetrics_compile_UIFontMetrics_init_forTextStyle(_ r: Recorder) {
    let _: (UIFont.TextStyle) -> UIFontMetrics = { UIFontMetrics(forTextStyle: $0) }
    r.record("compiled", true)
}
