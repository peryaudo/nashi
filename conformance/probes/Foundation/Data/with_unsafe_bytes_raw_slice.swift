// SPDX-License-Identifier: Apache-2.0
// The raw buffer of a slice covers only the slice.
import Foundation
import ProbeKit

func probe_Foundation_Data_with_unsafe_bytes_raw_slice(_ r: Recorder) {
    let d = Data([1, 2, 3, 4, 5, 6])
    let copy: [UInt8] = d[2..<5].withUnsafeBytes { (b: UnsafeRawBufferPointer) in Array(b) }
    r.record("bytes", copy)
}
