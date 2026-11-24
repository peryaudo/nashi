// SPDX-License-Identifier: Apache-2.0
// Filling the whole mutable raw buffer.
import Foundation
import ProbeKit

func probe_Foundation_Data_with_unsafe_mutable_bytes_raw_fill(_ r: Recorder) {
    var d = Data(count: 6)
    d.withUnsafeMutableBytes { (b: UnsafeMutableRawBufferPointer) in
        for i in 0..<b.count { b[i] = UInt8(i * 2) }
    }
    r.record("bytes", Array(d))
}
