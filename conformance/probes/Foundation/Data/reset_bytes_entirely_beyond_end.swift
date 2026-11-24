// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: a range that begins past the end, and what fills the gap.
import Foundation
import ProbeKit

func probe_Foundation_Data_reset_bytes_entirely_beyond_end(_ r: Recorder) {
    var d = Data([1, 2, 3])
    d.resetBytes(in: 5..<7)
    r.record("bytes", Array(d))
}
