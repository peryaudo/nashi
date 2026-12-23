// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import CoreGraphics
import ProbeKit

func probe_UIKit_UIFontMetrics_compile_type_UIFontMetrics(_ r: Recorder) {
    let _: UIFontMetrics.Type = UIFontMetrics.self
    r.record("compiled", true)
}
