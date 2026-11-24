// SPDX-License-Identifier: Apache-2.0
// Interaction: writing to the advanced value leaves the source alone.
import Foundation
import ProbeKit

func probe_Foundation_Data_advanced_by_independent(_ r: Recorder) {
    let d = Data([1, 2, 3, 4])
    var a = d.advanced(by: 1)
    a[a.startIndex] = 9
    r.record("source", Array(d))
    r.record("advanced", Array(a))
}
