// SPDX-License-Identifier: Apache-2.0
// Counts around the steps between larger units, file style.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_held_near_giga_file(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .file
    let textCounts: [Int64] = [998_700, 1_000_001, 999_700_000, 1_000_300_000, 999_600_000_000]
    r.record("text", textCounts.map { f.string(fromByteCount: $0) })
}
