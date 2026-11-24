// SPDX-License-Identifier: Apache-2.0
// Boundary: an empty buffer removes the range.
import Foundation
import ProbeKit

func probe_Foundation_Data_replace_subrange_buffer_empty(_ r: Recorder) {
    var d = Data([1, 2, 3, 4])
    d.replaceSubrange(1..<3, with: UnsafeBufferPointer<UInt8>(start: nil, count: 0))
    r.record("bytes", Array(d))
}
