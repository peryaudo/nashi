// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FirstAppInventory_compile_type_UIImpactFeedbackGenerator_FeedbackStyle(_ r: Recorder) {
    _ = UIImpactFeedbackGenerator.FeedbackStyle.self
    r.record("compiles", true)
}
