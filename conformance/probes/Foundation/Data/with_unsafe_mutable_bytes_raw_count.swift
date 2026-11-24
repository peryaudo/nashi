// SPDX-License-Identifier: Apache-2.0
// The mutable raw buffer has as many bytes as the data.
import Foundation
import ProbeKit

func probe_Foundation_Data_with_unsafe_mutable_bytes_raw_count(_ r: Recorder) {
    var d = Data([1, 2, 3, 4, 5])
    let n: Int = d.withUnsafeMutableBytes { (b: UnsafeMutableRawBufferPointer) in b.count }
    r.record("count", n)
}
