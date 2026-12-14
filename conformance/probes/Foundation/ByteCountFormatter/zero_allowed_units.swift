// SPDX-License-Identifier: Apache-2.0
// U13: zero with several non-empty allowedUnits.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_zero_allowed_units(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .decimal
    let sets: [ByteCountFormatter.Units] = [.useBytes, .useKB, .useMB, [.useGB, .useTB], [.useMB, .useBytes], .useAll]
    r.record("zero", sets.map { units -> String in
        f.allowedUnits = units
        return f.string(fromByteCount: 0)
    })
}
