// SPDX-License-Identifier: Apache-2.0
// Interaction: resetting a copy leaves the first value alone.
import Foundation
import ProbeKit

func probe_Foundation_Data_reset_bytes_copy_on_write(_ r: Recorder) {
    let d = Data([1, 2, 3])
    var e = d
    e.resetBytes(in: 0..<2)
    r.record("original", Array(d))
    r.record("copy", Array(e))
}
