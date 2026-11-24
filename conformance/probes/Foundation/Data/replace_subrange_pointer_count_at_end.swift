// SPDX-License-Identifier: Apache-2.0
// Interaction: the empty range at endIndex appends, like append(_:count:).
import Foundation
import ProbeKit

func probe_Foundation_Data_replace_subrange_pointer_count_at_end(_ r: Recorder) {
    var d = Data([1, 2])
    var e = d
    let source: [UInt8] = [3, 4]
    source.withUnsafeBytes { d.replaceSubrange(2..<2, with: $0.baseAddress!, count: 2) }
    source.withUnsafeBufferPointer { e.append($0.baseAddress!, count: 2) }
    r.record("bytes", Array(d))
    r.record("sameAsAppend", d == e)
}
