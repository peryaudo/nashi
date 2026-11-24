// SPDX-License-Identifier: Apache-2.0
// Fewer bytes than the range holds make the data shorter.
import Foundation
import ProbeKit

func probe_Foundation_Data_replace_subrange_pointer_count_shrink(_ r: Recorder) {
    var d = Data([1, 2, 3, 4, 5])
    let source: [UInt8] = [9]
    source.withUnsafeBytes { d.replaceSubrange(0..<4, with: $0.baseAddress!, count: 1) }
    r.record("bytes", Array(d))
}
