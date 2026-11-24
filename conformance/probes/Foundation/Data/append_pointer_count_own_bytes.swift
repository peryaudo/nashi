// SPDX-License-Identifier: Apache-2.0
// Interaction: appending bytes read from a copy of the same buffer.
import Foundation
import ProbeKit

func probe_Foundation_Data_append_pointer_count_own_bytes(_ r: Recorder) {
    var d = Data([1, 2])
    let copy = Array(d)
    copy.withUnsafeBufferPointer { d.append($0.baseAddress!, count: 2) }
    r.record("bytes", Array(d))
}
