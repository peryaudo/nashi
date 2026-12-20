// SPDX-License-Identifier: Apache-2.0
import Foundation
import CoreGraphics
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_FirstAppInventory_compile_UIFeedbackGenerator_init(_ r: Recorder) {
    let reference = { () -> UIFeedbackGenerator in UIFeedbackGenerator() }
    _ = reference
    r.record("compiles", true)
}
