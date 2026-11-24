// SPDX-License-Identifier: Apache-2.0
// Interaction: bytes appended to a buffer made with a capacity start at index 0.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_capacity_then_append(_ r: Recorder) {
    var d = Data(capacity: 4)
    d.append(Data([7, 8, 9, 10, 11, 12]))
    r.record("bytes", Array(d))
    r.record("startIndex", d.startIndex)
}
