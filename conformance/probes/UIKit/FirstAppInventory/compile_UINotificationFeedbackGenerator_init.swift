// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FirstAppInventory_compile_UINotificationFeedbackGenerator_init(_ r: Recorder) {
    let reference = { () -> UINotificationFeedbackGenerator in UINotificationFeedbackGenerator() }
    _ = reference
    r.record("compiles", true)
}
