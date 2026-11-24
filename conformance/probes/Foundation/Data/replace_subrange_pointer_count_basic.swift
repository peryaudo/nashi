// SPDX-License-Identifier: Apache-2.0
// replaceSubrange(_:with:count:) takes that many bytes from memory.
import Foundation
import ProbeKit

func probe_Foundation_Data_replace_subrange_pointer_count_basic(_ r: Recorder) {
    var d = Data([1, 2, 3, 4])
    let source: [UInt8] = [8, 9]
    source.withUnsafeBytes { d.replaceSubrange(1..<3, with: $0.baseAddress!, count: 2) }
    r.record("bytes", Array(d))
}
