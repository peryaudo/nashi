// SPDX-License-Identifier: Apache-2.0
// Two 300-byte buffers that differ in byte 150.
import Foundation
import ProbeKit

func probe_Foundation_Data_equal_large_differ_in_middle(_ r: Recorder) {
    let a = Data(repeating: 7, count: 300)
    var b = a
    b[150] = 8
    r.record("equal", a == b)
}
