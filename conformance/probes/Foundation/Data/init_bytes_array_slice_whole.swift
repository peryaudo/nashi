// SPDX-License-Identifier: Apache-2.0
// Interaction: the slice of a whole array gives the same value as the array.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_bytes_array_slice_whole(_ r: Recorder) {
    let a: [UInt8] = [8, 9]
    let s: ArraySlice<UInt8> = a[...]
    r.record("equal", Data(bytes: s) == Data(bytes: a))
}
