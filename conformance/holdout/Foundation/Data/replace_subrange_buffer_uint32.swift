// SPDX-License-Identifier: Apache-2.0
// One UInt32 replaces two bytes with four.
import Foundation
import ProbeKit

func probe_Foundation_Data_replace_subrange_buffer_uint32(_ r: Recorder) {
    var d = Data([1, 2, 3, 4])
    let source: [UInt32] = [0x0D0C0B0A]
    source.withUnsafeBufferPointer { d.replaceSubrange(1..<3, with: $0) }
    r.record("bytes", Array(d))
}
