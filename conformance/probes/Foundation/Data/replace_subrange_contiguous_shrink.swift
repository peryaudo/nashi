// SPDX-License-Identifier: Apache-2.0
// A shorter array makes the data shorter.
import Foundation
import ProbeKit

func probe_Foundation_Data_replace_subrange_contiguous_shrink(_ r: Recorder) {
    var d = Data([1, 2, 3, 4, 5])
    d.replaceSubrange(2..<5, with: [9] as [UInt8])
    r.record("bytes", Array(d))
}
