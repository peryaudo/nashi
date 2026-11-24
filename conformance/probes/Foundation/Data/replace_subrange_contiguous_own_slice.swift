// SPDX-License-Identifier: Apache-2.0
// Interaction: a slice of the same buffer as the replacement.
import Foundation
import ProbeKit

func probe_Foundation_Data_replace_subrange_contiguous_own_slice(_ r: Recorder) {
    var d = Data([1, 2, 3, 4])
    d.replaceSubrange(2..<4, with: d[0..<2])
    r.record("bytes", Array(d))
}
