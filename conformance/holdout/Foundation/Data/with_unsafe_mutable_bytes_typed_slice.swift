// SPDX-License-Identifier: Apache-2.0
// The typed mutable pointer of a slice points at the slice's first byte.
import Foundation
import ProbeKit

func probe_Foundation_Data_with_unsafe_mutable_bytes_typed_slice(_ r: Recorder) {
    let d = Data([1, 2, 3, 4, 5])
    var s = d[2...]
    s.withUnsafeMutableBytes { (p: UnsafeMutablePointer<UInt8>) in p.pointee = 30 }
    r.record("slice", Array(s))
    r.record("parent", Array(d))
}
