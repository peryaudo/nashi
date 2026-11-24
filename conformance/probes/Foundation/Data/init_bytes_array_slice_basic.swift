// SPDX-License-Identifier: Apache-2.0
// init(bytes:) with an ArraySlice starts at index 0.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_bytes_array_slice_basic(_ r: Recorder) {
    let a: [UInt8] = [1, 2, 3, 4, 5]
    let s: ArraySlice<UInt8> = a[1..<4]
    let d = Data(bytes: s)
    r.record("bytes", Array(d))
    r.record("startIndex", d.startIndex)
}
