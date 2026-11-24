// SPDX-License-Identifier: Apache-2.0
// Boundary: setting count to 0.
import Foundation
import ProbeKit

func probe_Foundation_Data_count_set_zero(_ r: Recorder) {
    var d = Data([1, 2, 3])
    d.count = 0
    r.record("isEmpty", d.isEmpty)
    r.record("endIndex", d.endIndex)
}
