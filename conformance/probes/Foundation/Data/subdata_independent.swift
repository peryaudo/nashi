// SPDX-License-Identifier: Apache-2.0
// Interaction: writing to the copy leaves the source alone.
import Foundation
import ProbeKit

func probe_Foundation_Data_subdata_independent(_ r: Recorder) {
    let d = Data([1, 2, 3, 4])
    var s = d.subdata(in: 1..<3)
    s[0] = 9
    r.record("source", Array(d))
    r.record("copy", Array(s))
}
