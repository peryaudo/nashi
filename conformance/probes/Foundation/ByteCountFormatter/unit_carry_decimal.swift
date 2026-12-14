// SPDX-License-Identifier: Apache-2.0
// U6: rounding that may reach the next unit above megabytes, decimal.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_unit_carry_decimal(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .decimal
    let textCounts: [Int64] = [999_949_999, 999_950_000, 999_999_999, 999_995_000_000, 999_999_999_999, 999_999_999_999_999]
    r.record("text", textCounts.map { f.string(fromByteCount: $0) })
}
