// SPDX-License-Identifier: Apache-2.0
// Interaction: the typed pointer of a slice points at the slice's first byte.
import Foundation
import ProbeKit

func probe_Foundation_Data_with_unsafe_bytes_typed_slice(_ r: Recorder) {
    let d = Data([1, 2, 3, 4, 5])
    let v: UInt8 = d[3...].withUnsafeBytes { (p: UnsafePointer<UInt8>) in p.pointee }
    r.record("first", v)
}
