// SPDX-License-Identifier: Apache-2.0
// Binary KB around 2^52 KB, negative counts.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_binary_limit_kb_quarter_negative(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .binary
    f.allowedUnits = .useKB
    let counts: [Int64] = [
        -((Int64(1) << 62) - 1536),
        -((Int64(1) << 62) - 1024),
        -((Int64(1) << 62) - 513),
        -((Int64(1) << 62) - 512),
        -((Int64(1) << 62) - 511),
        -((Int64(1) << 62) - 1),
        -((Int64(1) << 62) + 0),
        -((Int64(1) << 62) + 1),
        -((Int64(1) << 62) + 511),
        -((Int64(1) << 62) + 512),
        -((Int64(1) << 62) + 513),
        -((Int64(1) << 62) + 1024),
        -((Int64(1) << 62) + 1536),
    ]
    r.record("text", counts.map { f.string(fromByteCount: $0) })
}
