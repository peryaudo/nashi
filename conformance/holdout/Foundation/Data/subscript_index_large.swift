// SPDX-License-Identifier: Apache-2.0
// Reading and writing byte 150 of a 200-byte buffer.
import Foundation
import ProbeKit

func probe_Foundation_Data_subscript_index_large(_ r: Recorder) {
    var d = Data(count: 200)
    d[150] = 0xEE
    r.record("at150", d[150])
    r.record("at149", d[149])
    r.record("nonZeroCount", d.filter { $0 != 0 }.count)
}
