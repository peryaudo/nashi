// SPDX-License-Identifier: Apache-2.0
// Only the counted bytes are appended.
import Foundation
import ProbeKit

func probe_Foundation_Data_append_pointer_count_partial(_ r: Recorder) {
    var d = Data([1])
    let source: [UInt8] = [2, 3, 4]
    source.withUnsafeBufferPointer { d.append($0.baseAddress!, count: 2) }
    r.record("bytes", Array(d))
}
