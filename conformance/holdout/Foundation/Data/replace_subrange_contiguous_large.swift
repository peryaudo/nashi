// SPDX-License-Identifier: Apache-2.0
// Replacing two bytes with a hundred.
import Foundation
import ProbeKit

func probe_Foundation_Data_replace_subrange_contiguous_large(_ r: Recorder) {
    var d = Data([1, 2, 3, 4])
    d.replaceSubrange(1..<3, with: [UInt8](repeating: 9, count: 100))
    r.record("count", d.count)
    r.record("first", d[0])
    r.record("at1", d[1])
    r.record("at100", d[100])
    r.record("last", d[101])
}
