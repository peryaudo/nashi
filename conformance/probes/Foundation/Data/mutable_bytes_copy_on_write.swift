// SPDX-License-Identifier: Apache-2.0
// Interaction: writing through the mutable raw span of a copy leaves the first value alone.
import Foundation
import ProbeKit

func probe_Foundation_Data_mutable_bytes_copy_on_write(_ r: Recorder) {
    let d = Data([1, 2, 3])
    var e = d
    do {
        var s = e.mutableBytes
        s.storeBytes(of: UInt8(0), toByteOffset: 0, as: UInt8.self)
    }
    r.record("original", Array(d))
    r.record("copy", Array(e))
}
