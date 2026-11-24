// SPDX-License-Identifier: Apache-2.0
// Interaction: a Data as the replacement.
import Foundation
import ProbeKit

func probe_Foundation_Data_replace_subrange_contiguous_data_argument(_ r: Recorder) {
    var d = Data([1, 2, 3])
    d.replaceSubrange(1..<2, with: Data([8, 9]))
    r.record("bytes", Array(d))
}
