// SPDX-License-Identifier: Apache-2.0
// Interaction: appending to a repeated buffer.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_repeating_then_append(_ r: Recorder) {
    var d = Data(repeating: 1, count: 2)
    d.append(Data(repeating: 2, count: 3))
    r.record("bytes", Array(d))
}
