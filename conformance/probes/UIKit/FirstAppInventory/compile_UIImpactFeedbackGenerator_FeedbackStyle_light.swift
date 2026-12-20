// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FirstAppInventory_compile_UIImpactFeedbackGenerator_FeedbackStyle_light(_ r: Recorder) {
    let _: UIImpactFeedbackGenerator.FeedbackStyle = UIImpactFeedbackGenerator.FeedbackStyle.light
    r.record("compiles", true)
}
