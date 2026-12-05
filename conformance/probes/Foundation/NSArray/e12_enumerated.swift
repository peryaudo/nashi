// SPDX-License-Identifier: Apache-2.0
// E12: a.enumerated() offsets through the Sequence conformance.
import Foundation
import ProbeKit

/// An NSArray made with init(array:) from Swift strings.
private func strs(_ s: [String]) -> NSArray { NSArray(array: s) }

func probe_Foundation_NSArray_e12_enumerated(_ r: Recorder) {
    r.record("offsets", strs(["a", "b", "c"]).enumerated().map { $0.offset })
}
