// SPDX-License-Identifier: Apache-2.0
// Appending 100 bytes to 100 bytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_append_data_large(_ r: Recorder) {
    var d = Data(repeating: 1, count: 100)
    d.append(Data(repeating: 2, count: 100))
    r.record("count", d.count)
    r.record("at99", d[99])
    r.record("at100", d[100])
    r.record("last", d[199])
}
