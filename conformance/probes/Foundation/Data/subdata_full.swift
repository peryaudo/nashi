// SPDX-License-Identifier: Apache-2.0
// Boundary: the whole range gives an equal value.
import Foundation
import ProbeKit

func probe_Foundation_Data_subdata_full(_ r: Recorder) {
    let d = Data([1, 2, 3])
    r.record("equal", d.subdata(in: 0..<3) == d)
}
