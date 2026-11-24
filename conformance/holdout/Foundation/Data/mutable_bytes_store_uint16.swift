// SPDX-License-Identifier: Apache-2.0
// Storing a wider value through the mutable raw span.
import Foundation
import ProbeKit

func probe_Foundation_Data_mutable_bytes_store_uint16(_ r: Recorder) {
    var d = Data(count: 4)
    do {
        var s = d.mutableBytes
        s.storeBytes(of: UInt16(0x0102).littleEndian, toByteOffset: 1, as: UInt16.self)
    }
    r.record("bytes", Array(d))
}
