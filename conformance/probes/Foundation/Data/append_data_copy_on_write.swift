// SPDX-License-Identifier: Apache-2.0
// Interaction: appending to a copy leaves the first value alone.
import Foundation
import ProbeKit

func probe_Foundation_Data_append_data_copy_on_write(_ r: Recorder) {
    let d = Data([1, 2])
    var e = d
    e.append(Data([3]))
    r.record("original", Array(d))
    r.record("copy", Array(e))
}
