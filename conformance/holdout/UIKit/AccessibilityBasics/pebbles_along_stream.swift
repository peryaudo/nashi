// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_AccessibilityBasics_pebbles_along_stream(_ r: Recorder) {
    let inputs: [UInt64] = [0, 4, 1 << 50, (1 << 53) | 8]
    r.record("roundTrip", inputs.map { UIAccessibilityTraits(rawValue: $0).rawValue })
}
