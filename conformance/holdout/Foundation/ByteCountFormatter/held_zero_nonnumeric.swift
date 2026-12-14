// SPDX-License-Identifier: Apache-2.0
// Zero with nonnumeric formatting switched, decimal and binary.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_held_zero_nonnumeric(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .binary
    f.allowsNonnumericFormatting = false
    let offCounts: [Int64] = [0]
    r.record("off", offCounts.map { f.string(fromByteCount: $0) })
    f.allowsNonnumericFormatting = true
    let onCounts: [Int64] = [0]
    r.record("on", onCounts.map { f.string(fromByteCount: $0) })
    f.countStyle = .decimal
    let decimalOnCounts: [Int64] = [0]
    r.record("decimalOn", decimalOnCounts.map { f.string(fromByteCount: $0) })
}
