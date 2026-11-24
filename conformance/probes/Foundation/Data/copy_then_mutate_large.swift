// SPDX-License-Identifier: Apache-2.0
// The same for a 300-byte buffer.
import Foundation
import ProbeKit

func probe_Foundation_Data_copy_then_mutate_large(_ r: Recorder) {
    var d = Data(repeating: 1, count: 300)
    let before = d
    d[299] = 2
    r.record("beforeLast", before[299])
    r.record("afterLast", d[299])
    r.record("equal", before == d)
}
