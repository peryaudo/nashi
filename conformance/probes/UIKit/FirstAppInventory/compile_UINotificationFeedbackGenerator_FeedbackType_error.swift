// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FirstAppInventory_compile_UINotificationFeedbackGenerator_FeedbackType_error(_ r: Recorder) {
    let _: UINotificationFeedbackGenerator.FeedbackType = UINotificationFeedbackGenerator.FeedbackType.error
    r.record("compiles", true)
}
