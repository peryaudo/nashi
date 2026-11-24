// SPDX-License-Identifier: Apache-2.0
// A range that reaches past the end resizes the data to fit.
import Foundation
import ProbeKit

func probe_Foundation_Data_reset_bytes_beyond_end_grows(_ r: Recorder) {
    var d = Data([1, 2, 3])
    d.resetBytes(in: 2..<6)
    r.record("bytes", Array(d))
}
