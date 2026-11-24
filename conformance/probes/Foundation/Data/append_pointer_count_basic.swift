// SPDX-License-Identifier: Apache-2.0
// append(_:count:) adds that many bytes from memory.
import Foundation
import ProbeKit

func probe_Foundation_Data_append_pointer_count_basic(_ r: Recorder) {
    var d = Data([1])
    let source: [UInt8] = [2, 3, 4]
    source.withUnsafeBufferPointer { d.append($0.baseAddress!, count: 3) }
    r.record("bytes", Array(d))
}
