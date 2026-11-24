// SPDX-License-Identifier: Apache-2.0
// Boundary: setting count to its own value changes nothing.
import Foundation
import ProbeKit

func probe_Foundation_Data_count_set_same(_ r: Recorder) {
    var d = Data([1, 2, 3])
    d.count = 3
    r.record("bytes", Array(d))
}
