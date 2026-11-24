// SPDX-License-Identifier: Apache-2.0
// The bytes appended are the element count times the element's size.
import Foundation
import ProbeKit

func probe_Foundation_Data_append_buffer_uint16(_ r: Recorder) {
    var d = Data([0xFF])
    let source: [UInt16] = [0x0201, 0x0403]
    source.withUnsafeBufferPointer { d.append($0) }
    r.record("bytes", Array(d))
}
