// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FirstAppInventory_compile_ownership_type_UINotificationFeedbackGenerator(_ r: Recorder) {
    _ = UIKit.UINotificationFeedbackGenerator.self
    r.record("compiles", true)
}
