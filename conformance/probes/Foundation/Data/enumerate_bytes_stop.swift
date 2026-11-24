// SPDX-License-Identifier: Apache-2.0
// Setting the stop flag in the first call: the number of calls.
import Foundation
import ProbeKit

func probe_Foundation_Data_enumerate_bytes_stop(_ r: Recorder) {
    let d = Data(count: 1000)
    var calls = 0
    d.enumerateBytes { _, _, stop in
        calls += 1
        stop = true
    }
    r.record("calls", calls)
}
