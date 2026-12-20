// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FirstAppInventory_compile_UIImpactFeedbackGenerator_impactOccurred(_ r: Recorder) {
    let reference = { (generator: UIImpactFeedbackGenerator) -> Void in generator.impactOccurred() }
    _ = reference
    r.record("compiles", true)
}
