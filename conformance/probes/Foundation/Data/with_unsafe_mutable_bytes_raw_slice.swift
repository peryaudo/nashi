// SPDX-License-Identifier: Apache-2.0
// The mutable raw buffer of a slice covers only the slice, and the parent is left alone.
import Foundation
import ProbeKit

func probe_Foundation_Data_with_unsafe_mutable_bytes_raw_slice(_ r: Recorder) {
    let d = Data([1, 2, 3, 4, 5])
    var s = d[1..<4]
    let n: Int = s.withUnsafeMutableBytes { (b: UnsafeMutableRawBufferPointer) in
        b[0] = 20
        return b.count
    }
    r.record("count", n)
    r.record("slice", Array(s))
    r.record("parent", Array(d))
}
