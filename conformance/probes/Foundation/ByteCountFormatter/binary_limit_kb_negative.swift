// SPDX-License-Identifier: Apache-2.0
// Binary KB rounding on both sides of the half steps above Int64.min.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_binary_limit_kb_negative(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .binary
    f.allowedUnits = .useKB
    let offsets: [Int64] = [0, 1, 511, 512, 513, 1023, 1024, 1536]
    r.record("text", offsets.map { f.string(fromByteCount: Int64.min + $0) })
}
