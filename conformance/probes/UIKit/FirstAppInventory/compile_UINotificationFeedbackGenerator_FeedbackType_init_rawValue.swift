// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FirstAppInventory_compile_UINotificationFeedbackGenerator_FeedbackType_init_rawValue(_ r: Recorder) {
    let reference = { (value: Int) -> UINotificationFeedbackGenerator.FeedbackType? in UINotificationFeedbackGenerator.FeedbackType(rawValue: value) }
    _ = reference
    r.record("compiles", true)
}
