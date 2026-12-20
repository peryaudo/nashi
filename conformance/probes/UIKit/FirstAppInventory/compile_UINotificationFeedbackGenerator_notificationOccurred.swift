// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FirstAppInventory_compile_UINotificationFeedbackGenerator_notificationOccurred(_ r: Recorder) {
    let reference = { (generator: UINotificationFeedbackGenerator, type: UINotificationFeedbackGenerator.FeedbackType) -> Void in generator.notificationOccurred(type) }
    _ = reference
    r.record("compiles", true)
}
