// SPDX-License-Identifier: Apache-2.0
// replaceSubrange(_:with:) with an array of bytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_replace_subrange_contiguous_basic(_ r: Recorder) {
    var d = Data([1, 2, 3, 4, 5])
    d.replaceSubrange(1..<3, with: [20, 21] as [UInt8])
    r.record("bytes", Array(d))
}
