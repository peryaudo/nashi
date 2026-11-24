// SPDX-License-Identifier: Apache-2.0
// Interaction: append(contentsOf:) with a slice of the same buffer.
import Foundation
import ProbeKit

func probe_Foundation_Data_append_contents_of_own_slice(_ r: Recorder) {
    var d = Data([1, 2, 3, 4])
    d.append(contentsOf: d[1..<3])
    r.record("bytes", Array(d))
}
