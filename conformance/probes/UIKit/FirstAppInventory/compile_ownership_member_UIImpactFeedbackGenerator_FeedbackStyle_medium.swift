// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FirstAppInventory_compile_ownership_member_UIImpactFeedbackGenerator_FeedbackStyle_medium(_ r: Recorder) {
    let reference = { UIKit.UIImpactFeedbackGenerator.FeedbackStyle.medium }
    _ = reference
    r.record("compiles", true)
}
