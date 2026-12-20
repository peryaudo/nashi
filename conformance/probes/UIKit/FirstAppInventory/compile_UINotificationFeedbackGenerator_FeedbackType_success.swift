// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FirstAppInventory_compile_UINotificationFeedbackGenerator_FeedbackType_success(_ r: Recorder) {
    let _: UINotificationFeedbackGenerator.FeedbackType = UINotificationFeedbackGenerator.FeedbackType.success
    r.record("compiles", true)
}
