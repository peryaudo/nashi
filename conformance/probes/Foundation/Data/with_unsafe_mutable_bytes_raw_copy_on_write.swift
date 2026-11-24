// SPDX-License-Identifier: Apache-2.0
// Interaction: writing through the mutable raw buffer of a copy leaves the first value alone.
import Foundation
import ProbeKit

func probe_Foundation_Data_with_unsafe_mutable_bytes_raw_copy_on_write(_ r: Recorder) {
    let d = Data([1, 2, 3])
    var e = d
    e.withUnsafeMutableBytes { (b: UnsafeMutableRawBufferPointer) in b[2] = 0 }
    r.record("original", Array(d))
    r.record("copy", Array(e))
}
