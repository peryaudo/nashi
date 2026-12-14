// SPDX-License-Identifier: Apache-2.0
// Counts around the steps between larger units, binary style.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_held_near_giga_binary(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .binary
    let textCounts: [Int64] = [1_022_000, 1_049_000, 1_072_000_000, 1_074_000_000, 1_099_000_000_000]
    r.record("text", textCounts.map { f.string(fromByteCount: $0) })
}
