// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FirstAppInventory_compile_ownership_member_UINotificationFeedbackGenerator_FeedbackType_error(_ r: Recorder) {
    let reference = { UIKit.UINotificationFeedbackGenerator.FeedbackType.error }
    _ = reference
    r.record("compiles", true)
}
