// SPDX-License-Identifier: Apache-2.0
// Setting count lower keeps the first bytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_count_set_shrink(_ r: Recorder) {
    var d = Data([1, 2, 3, 4, 5])
    d.count = 2
    r.record("bytes", Array(d))
}
