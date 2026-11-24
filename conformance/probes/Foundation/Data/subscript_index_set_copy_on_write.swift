// SPDX-License-Identifier: Apache-2.0
// Interaction: a byte written to a copy is not seen in the first value.
import Foundation
import ProbeKit

func probe_Foundation_Data_subscript_index_set_copy_on_write(_ r: Recorder) {
    let d = Data([1, 2, 3])
    var e = d
    e[0] = 7
    r.record("original", Array(d))
    r.record("copy", Array(e))
}
