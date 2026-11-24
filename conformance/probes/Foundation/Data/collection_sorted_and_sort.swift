// SPDX-License-Identifier: Apache-2.0
// Interaction: the overview says the content can be sorted.
import Foundation
import ProbeKit

func probe_Foundation_Data_collection_sorted_and_sort(_ r: Recorder) {
    var d = Data([3, 1, 2])
    r.record("sorted", d.sorted())
    d.sort()
    r.record("afterSort", Array(d))
}
