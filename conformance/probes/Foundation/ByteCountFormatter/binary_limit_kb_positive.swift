// SPDX-License-Identifier: Apache-2.0
// Binary KB rounding on both sides of the half steps below Int64.max.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_binary_limit_kb_positive(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .binary
    f.allowedUnits = .useKB
    let offsets: [Int64] = [2048, 1536, 1535, 1024, 1023, 513, 512, 511, 256, 0]
    r.record("text", offsets.map { f.string(fromByteCount: Int64.max - $0) })
}
