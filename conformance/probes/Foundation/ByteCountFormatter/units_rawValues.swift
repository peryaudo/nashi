// SPDX-License-Identifier: Apache-2.0
// U1: rawValue of every Units constant and of the empty set.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_units_rawValues(_ r: Recorder) {
    let units: [ByteCountFormatter.Units] = [.useBytes, .useKB, .useMB, .useGB, .useTB, .usePB, .useEB, .useZB, .useYBOrHigher, .useAll]
    r.record("constants", units.map { $0.rawValue })
    let empty: ByteCountFormatter.Units = []
    r.record("empty", empty.rawValue)
}
