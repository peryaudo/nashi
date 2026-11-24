// SPDX-License-Identifier: Apache-2.0
// replaceSubrange(_:with:) with a buffer of bytes.
import Foundation
import ProbeKit

func probe_Foundation_Data_replace_subrange_buffer_uint8(_ r: Recorder) {
    var d = Data([1, 2, 3, 4])
    let source: [UInt8] = [8, 9]
    source.withUnsafeBufferPointer { d.replaceSubrange(1..<3, with: $0) }
    r.record("bytes", Array(d))
}
