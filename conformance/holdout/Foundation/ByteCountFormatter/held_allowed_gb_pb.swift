// SPDX-License-Identifier: Apache-2.0
// allowedUnits = [.useGB, .usePB] across sizes.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_held_allowed_gb_pb(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .memory
    f.allowedUnits = [.useGB, .usePB]
    let textCounts: [Int64] = [0, 3_000_000, 3_000_000_000, 3_000_000_000_000, 5_000_000_000_000_000]
    r.record("text", textCounts.map { f.string(fromByteCount: $0) })
}
