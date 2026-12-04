// SPDX-License-Identifier: Apache-2.0
// E9: underestimatedCount of a dictionary of 3 entries.
import Foundation
import ProbeKit

/// An NSNumber of an integer.
private func num(_ v: Int) -> NSNumber { NSNumber(value: v) }

func probe_Foundation_NSDictionary_e9_underestimated_three(_ r: Recorder) {
    let d = NSDictionary(objects: (0..<3).map { num($0) }, forKeys: (0..<3).map { num($0) })
    r.record("underestimated", d.underestimatedCount)
}
