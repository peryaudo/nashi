// SPDX-License-Identifier: Apache-2.0
// Boundary: an empty array removes the range.
import Foundation
import ProbeKit

func probe_Foundation_Data_replace_subrange_contiguous_empty(_ r: Recorder) {
    var d = Data([1, 2, 3, 4])
    d.replaceSubrange(0..<2, with: [UInt8]())
    r.record("bytes", Array(d))
    r.record("startIndex", d.startIndex)
}
