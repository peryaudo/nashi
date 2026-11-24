// SPDX-License-Identifier: Apache-2.0
// Interaction: a byte written into a zeroed buffer leaves the others zero.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_count_then_set(_ r: Recorder) {
    var d = Data(count: 4)
    d[2] = 0x7F
    r.record("bytes", Array(d))
}
