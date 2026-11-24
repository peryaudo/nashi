// SPDX-License-Identifier: Apache-2.0
// resetBytes(in:) sets the bytes of the range to 0.
import Foundation
import ProbeKit

func probe_Foundation_Data_reset_bytes_middle(_ r: Recorder) {
    var d = Data([1, 2, 3, 4, 5])
    d.resetBytes(in: 1..<3)
    r.record("bytes", Array(d))
}
