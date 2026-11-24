// SPDX-License-Identifier: Apache-2.0
// Boundary: a count of 0 with a valid pointer.
import Foundation
import ProbeKit

func probe_Foundation_Data_init_bytes_count_zero(_ r: Recorder) {
    let source: [UInt8] = [10, 20, 30]
    let d = source.withUnsafeBytes { Data(bytes: $0.baseAddress!, count: 0) }
    r.record("count", d.count)
}
