// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FirstAppInventory_compile_type_UINotificationFeedbackGenerator_FeedbackType(_ r: Recorder) {
    _ = UINotificationFeedbackGenerator.FeedbackType.self
    r.record("compiles", true)
}
