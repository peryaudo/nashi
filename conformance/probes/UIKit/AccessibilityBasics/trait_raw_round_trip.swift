// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_AccessibilityBasics_trait_raw_round_trip(_ r: Recorder) {
    let inputs: [UInt64] = [0, 1, 1 << 53, (1 << 53) | 1, UInt64.max]
    r.record("roundTrip", inputs.map { UIAccessibilityTraits(rawValue: $0).rawValue })
}
