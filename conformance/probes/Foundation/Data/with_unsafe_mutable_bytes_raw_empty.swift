// SPDX-License-Identifier: Apache-2.0
// Boundary: the mutable raw buffer of an empty Data.
import Foundation
import ProbeKit

func probe_Foundation_Data_with_unsafe_mutable_bytes_raw_empty(_ r: Recorder) {
    var d = Data()
    let n: Int = d.withUnsafeMutableBytes { (b: UnsafeMutableRawBufferPointer) in b.count }
    r.record("count", n)
    r.record("stillEmpty", d.isEmpty)
}
