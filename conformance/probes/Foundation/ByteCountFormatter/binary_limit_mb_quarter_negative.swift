// SPDX-License-Identifier: Apache-2.0
// Nonadaptive binary MB around 2^62 bytes, negative counts.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_binary_limit_mb_quarter_negative(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .binary
    f.allowedUnits = .useMB
    f.isAdaptive = false
    let counts: [Int64] = [
        -((Int64(1) << 62) - 1572864),
        -((Int64(1) << 62) - 1048576),
        -((Int64(1) << 62) - 524289),
        -((Int64(1) << 62) - 524288),
        -((Int64(1) << 62) - 524287),
        -((Int64(1) << 62) - 1),
        -((Int64(1) << 62) + 0),
        -((Int64(1) << 62) + 1),
        -((Int64(1) << 62) + 524287),
        -((Int64(1) << 62) + 524288),
        -((Int64(1) << 62) + 524289),
        -((Int64(1) << 62) + 1048576),
        -((Int64(1) << 62) + 1572864),
    ]
    r.record("text", counts.map { f.string(fromByteCount: $0) })
}
