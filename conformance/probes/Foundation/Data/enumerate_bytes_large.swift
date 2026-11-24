// SPDX-License-Identifier: Apache-2.0
// Interaction: the regions of a 5,000-byte buffer add up to its count.
import Foundation
import ProbeKit

func probe_Foundation_Data_enumerate_bytes_large(_ r: Recorder) {
    let d = Data(repeating: 1, count: 5000)
    var total = 0
    var calls = 0
    d.enumerateBytes { buffer, _, _ in
        calls += 1
        total += buffer.count
    }
    r.record("calls", calls)
    r.record("total", total)
}
