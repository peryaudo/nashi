// SPDX-License-Identifier: Apache-2.0
// mutableBytes writes into the data.
import Foundation
import ProbeKit

func probe_Foundation_Data_mutable_bytes_store(_ r: Recorder) {
    var d = Data([1, 2, 3])
    do {
        var s = d.mutableBytes
        s.storeBytes(of: UInt8(9), toByteOffset: 2, as: UInt8.self)
    }
    r.record("bytes", Array(d))
}
