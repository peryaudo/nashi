// SPDX-License-Identifier: Apache-2.0
// Boundary: advancing by 0 gives an equal value.
import Foundation
import ProbeKit

func probe_Foundation_Data_advanced_by_zero(_ r: Recorder) {
    let d = Data([1, 2, 3])
    r.record("equal", d.advanced(by: 0) == d)
}
