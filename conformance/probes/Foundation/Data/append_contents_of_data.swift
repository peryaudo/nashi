// SPDX-License-Identifier: Apache-2.0
// Interaction: append(contentsOf:) with a Data.
import Foundation
import ProbeKit

func probe_Foundation_Data_append_contents_of_data(_ r: Recorder) {
    var d = Data([1])
    d.append(contentsOf: Data([4, 5]))
    r.record("bytes", Array(d))
}
