// SPDX-License-Identifier: Apache-2.0
// U6: rounding that may reach the next unit, binary.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_unit_carry_binary(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .binary
    let textCounts: [Int64] = [1_023_487, 1_023_488, 1_048_064, 1_073_689_395, 1_073_741_823, 1_099_511_627_775]
    r.record("text", textCounts.map { f.string(fromByteCount: $0) })
}
