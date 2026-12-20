// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FirstAppInventory_compile_type_UIFeedbackGenerator(_ r: Recorder) {
    _ = UIFeedbackGenerator.self
    let reference = { (value: UIFeedbackGenerator) -> NSObject in value }
    _ = reference
    r.record("compiles", true)
}
