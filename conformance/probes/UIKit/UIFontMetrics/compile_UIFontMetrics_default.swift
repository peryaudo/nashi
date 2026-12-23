// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontMetrics_compile_UIFontMetrics_default(_ r: Recorder) {
    let _: () -> UIFontMetrics = { UIFontMetrics.default }
    r.record("compiled", true)
}
