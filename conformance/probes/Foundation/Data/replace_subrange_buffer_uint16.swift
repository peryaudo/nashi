// SPDX-License-Identifier: Apache-2.0
// The replacement's size is the element count times the element's size.
import Foundation
import ProbeKit

func probe_Foundation_Data_replace_subrange_buffer_uint16(_ r: Recorder) {
    var d = Data([1, 2, 3])
    let source: [UInt16] = [0x0A09, 0x0C0B]
    source.withUnsafeBufferPointer { d.replaceSubrange(1..<2, with: $0) }
    r.record("bytes", Array(d))
}
