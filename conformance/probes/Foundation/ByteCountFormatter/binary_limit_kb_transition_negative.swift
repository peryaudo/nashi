// SPDX-License-Identifier: Apache-2.0
// Binary KB one byte and more around -2^61 and -2^60 bytes, negative counts.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_binary_limit_kb_transition_negative(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .binary
    f.allowedUnits = .useKB
    let offsets: [Int64] = [-1025, -1024, -769, -513, -512, -511, -257, -1, 0, 1, 511, 512, 513]
    for e in [60, 61] {
        let base: Int64 = Int64(1) << e
        r.record("at\(e)", offsets.map { f.string(fromByteCount: -(base + $0)) })
    }
}
