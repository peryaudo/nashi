// SPDX-License-Identifier: Apache-2.0
// Boundary: an empty range changes nothing.
import Foundation
import ProbeKit

func probe_Foundation_Data_reset_bytes_empty_range(_ r: Recorder) {
    var d = Data([1, 2, 3])
    d.resetBytes(in: 1..<1)
    r.record("bytes", Array(d))
}
