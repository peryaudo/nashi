// SPDX-License-Identifier: Apache-2.0
// Interaction: setting count on a copy leaves the first value alone.
import Foundation
import ProbeKit

func probe_Foundation_Data_count_set_copy_unaffected(_ r: Recorder) {
    let d = Data([1, 2, 3])
    var e = d
    e.count = 1
    r.record("original", Array(d))
    r.record("copy", Array(e))
}
