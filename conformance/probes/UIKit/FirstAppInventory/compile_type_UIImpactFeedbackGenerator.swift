// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FirstAppInventory_compile_type_UIImpactFeedbackGenerator(_ r: Recorder) {
    _ = UIImpactFeedbackGenerator.self
    let reference = { (value: UIImpactFeedbackGenerator) -> UIFeedbackGenerator in value }
    _ = reference
    r.record("compiles", true)
}
