// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FirstAppInventory_compile_type_UINotificationFeedbackGenerator(_ r: Recorder) {
    _ = UINotificationFeedbackGenerator.self
    let reference = { (value: UINotificationFeedbackGenerator) -> UIFeedbackGenerator in value }
    _ = reference
    r.record("compiles", true)
}
