// SPDX-License-Identifier: Apache-2.0
// Interaction: an empty range and a buffer insert bytes, and count follows.
import Foundation
import ProbeKit

func probe_Foundation_Data_replace_subrange_buffer_insert(_ r: Recorder) {
    var d = Data([1, 4])
    let source: [UInt8] = [2, 3]
    source.withUnsafeBufferPointer { d.replaceSubrange(1..<1, with: $0) }
    r.record("bytes", Array(d))
    r.record("count", d.count)
}
