// SPDX-License-Identifier: Apache-2.0
// Boundary: init(bytes:) with an empty ArraySlice.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_bytes_array_slice_empty(_ r: Recorder) {
    let a: [UInt8] = [1, 2, 3]
    let s: ArraySlice<UInt8> = a[2..<2]
    let d = Data(bytes: s)
    r.record("count", d.count)
}
