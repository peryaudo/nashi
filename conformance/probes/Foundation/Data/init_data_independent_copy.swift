// SPDX-License-Identifier: Apache-2.0
// Interaction: writing to the new value leaves the source alone.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_data_independent_copy(_ r: Recorder) {
    let source = Data([1, 2, 3])
    var d = Data(source)
    d[0] = 9
    r.record("source", Array(source))
    r.record("copy", Array(d))
}
