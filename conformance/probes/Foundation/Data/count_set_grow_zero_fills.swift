// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: what the new bytes hold when count is set higher.
import Foundation
import ProbeKit

func probe_Foundation_Data_count_set_grow_zero_fills(_ r: Recorder) {
    var d = Data([1, 2])
    d.count = 5
    r.record("bytes", Array(d))
}
