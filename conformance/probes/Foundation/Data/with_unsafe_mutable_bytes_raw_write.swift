// SPDX-License-Identifier: Apache-2.0
// withUnsafeMutableBytes with a raw buffer writes into the data.
import Foundation
import ProbeKit

func probe_Foundation_Data_with_unsafe_mutable_bytes_raw_write(_ r: Recorder) {
    var d = Data([1, 2, 3])
    d.withUnsafeMutableBytes { (b: UnsafeMutableRawBufferPointer) in b[0] = 9 }
    r.record("bytes", Array(d))
}
