// SPDX-License-Identifier: Apache-2.0
// Interaction: the overview says the content can be filtered; the result is a Data.
import Foundation
import ProbeKit

func probe_Foundation_Data_collection_filter_returns_data(_ r: Recorder) {
    let d = Data([1, 2, 3, 4, 5, 6])
    let even: Data = d.filter { $0 % 2 == 0 }
    r.record("bytes", Array(even))
    r.record("startIndex", even.startIndex)
}
