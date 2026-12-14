// SPDX-License-Identifier: Apache-2.0
// Numeric zero, padded, in other units and binary style.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_held_zero_numeric_padded(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .binary
    f.allowsNonnumericFormatting = false
    f.zeroPadsFractionDigits = true
    let sets: [ByteCountFormatter.Units] = [.useGB, .useTB, .useKB, .useBytes]
    r.record("zero", sets.map { units -> String in
        f.allowedUnits = units
        return f.string(fromByteCount: 0)
    })
}
