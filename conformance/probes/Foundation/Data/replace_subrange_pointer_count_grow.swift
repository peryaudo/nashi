// SPDX-License-Identifier: Apache-2.0
// More bytes than the range holds make the data longer.
import Foundation
import ProbeKit

func probe_Foundation_Data_replace_subrange_pointer_count_grow(_ r: Recorder) {
    var d = Data([1, 2, 3])
    let source: [UInt8] = [7, 8, 9, 10]
    source.withUnsafeBytes { d.replaceSubrange(1..<2, with: $0.baseAddress!, count: 4) }
    r.record("bytes", Array(d))
}
