// SPDX-License-Identifier: Apache-2.0
// Interaction: the array's later change is not seen.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_bytes_array_then_mutate_source(_ r: Recorder) {
    var a: Array<UInt8> = [1, 2, 3]
    let d = Data(bytes: a)
    a[0] = 100
    r.record("bytes", Array(d))
}
