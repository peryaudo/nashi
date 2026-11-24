// SPDX-License-Identifier: Apache-2.0
// Boundary: the whole range equals the buffer.
import Foundation
import ProbeKit

func probe_Foundation_Data_subscript_range_full(_ r: Recorder) {
    let d = Data([1, 2, 3])
    r.record("equal", d[0..<3] == d)
}
