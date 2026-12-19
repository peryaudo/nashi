// SPDX-License-Identifier: Apache-2.0
import UIKit
import Foundation
import ProbeKit

@MainActor
func probe_UIKit_UIGraphicsImageRenderer_range_switches(_ r: Recorder) {
    let f = UIGraphicsImageRendererFormat()
    for range in [UIGraphicsImageRendererFormat.Range.unspecified, .automatic, .extended, .standard] {
        f.preferredRange = range
        r.record("range_" + String(range.rawValue), [f.preferredRange.rawValue, f.prefersExtendedRange ? 1 : 0])
    }
    for range in [UIGraphicsImageRendererFormat.Range.standard, .extended] {
        for flag in [false, true] {
            f.preferredRange = range
            f.prefersExtendedRange = flag
            r.record(String(range.rawValue) + "_" + String(flag), f.preferredRange.rawValue)
        }
    }
}
