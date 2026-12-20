// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FirstAppInventory_compile_UIImpactFeedbackGenerator_FeedbackStyle_rigid(_ r: Recorder) {
    let _: UIImpactFeedbackGenerator.FeedbackStyle = UIImpactFeedbackGenerator.FeedbackStyle.rigid
    r.record("compiles", true)
}
