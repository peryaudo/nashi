// SPDX-License-Identifier: Apache-2.0
// Interaction: popFirst and popLast, and the indexes they leave.
import Foundation
import ProbeKit

func probe_Foundation_Data_collection_pop_first_and_last(_ r: Recorder) {
    var d = Data([1, 2, 3, 4])
    let first = d.popFirst()
    let last = d.popLast()
    r.record("first", first)
    r.record("last", last)
    r.record("bounds", [d.startIndex, d.endIndex])
    r.record("bytes", Array(d))
}
