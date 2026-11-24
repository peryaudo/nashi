// SPDX-License-Identifier: Apache-2.0
// Boundary: the whole range.
import Foundation
import ProbeKit

func probe_Foundation_Data_reset_bytes_full(_ r: Recorder) {
    var d = Data([1, 2, 3])
    d.resetBytes(in: 0..<3)
    r.record("bytes", Array(d))
}
