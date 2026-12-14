// SPDX-License-Identifier: Apache-2.0
// U13: zero in allowed units with nonnumeric formatting off.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_zero_allowed_units_numeric(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .decimal
    f.allowsNonnumericFormatting = false
    let sets: [ByteCountFormatter.Units] = [.useBytes, .useKB, .useMB, [.useGB, .useTB], .useAll]
    r.record("zero", sets.map { units -> String in
        f.allowedUnits = units
        return f.string(fromByteCount: 0)
    })
}
