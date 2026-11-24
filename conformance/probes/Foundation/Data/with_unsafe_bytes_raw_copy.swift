// SPDX-License-Identifier: Apache-2.0
// withUnsafeBytes with a raw buffer gives all bytes in order.
import Foundation
import ProbeKit

func probe_Foundation_Data_with_unsafe_bytes_raw_copy(_ r: Recorder) {
    let d = Data([1, 2, 3, 4])
    let copy: [UInt8] = d.withUnsafeBytes { (b: UnsafeRawBufferPointer) in Array(b) }
    r.record("bytes", copy)
}
