// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FirstAppInventory_compile_ownership_member_UINotificationFeedbackGenerator_notificationOccurred_error(_ r: Recorder) {
    let reference = { UIKit.UINotificationFeedbackGenerator().notificationOccurred(.error) }
    _ = reference
    r.record("compiles", true)
}
