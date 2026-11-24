// SPDX-License-Identifier: Apache-2.0
// Only the first bytes of a longer source are copied.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_bytes_count_partial(_ r: Recorder) {
    let source: [UInt8] = [5, 6, 7, 8, 9]
    let d = source.withUnsafeBytes { Data(bytes: $0.baseAddress!, count: 2) }
    r.record("bytes", Array(d))
}
