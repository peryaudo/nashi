// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FirstAppInventory_compile_UIImpactFeedbackGenerator_init_style(_ r: Recorder) {
    let reference = { (style: UIImpactFeedbackGenerator.FeedbackStyle) -> UIImpactFeedbackGenerator in UIImpactFeedbackGenerator(style: style) }
    _ = reference
    r.record("compiles", true)
}
