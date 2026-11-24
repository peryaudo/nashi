// SPDX-License-Identifier: Apache-2.0
// A longer array makes the data longer.
import Foundation
import ProbeKit

func probe_Foundation_Data_replace_subrange_contiguous_grow(_ r: Recorder) {
    var d = Data([1, 2, 3])
    d.replaceSubrange(0..<1, with: [7, 8, 9] as [UInt8])
    r.record("bytes", Array(d))
}
