// SPDX-License-Identifier: Apache-2.0
// append(_:count:) to an empty Data.
import Foundation
import ProbeKit

func probe_Foundation_Data_append_pointer_count_to_empty(_ r: Recorder) {
    var d = Data()
    let source: [UInt8] = [9, 8]
    source.withUnsafeBufferPointer { d.append($0.baseAddress!, count: 2) }
    r.record("bytes", Array(d))
    r.record("startIndex", d.startIndex)
}
