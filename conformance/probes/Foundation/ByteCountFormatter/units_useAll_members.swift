// SPDX-License-Identifier: Apache-2.0
// Which constants .useAll contains.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_units_useAll_members(_ r: Recorder) {
    let all: ByteCountFormatter.Units = .useAll
    let units: [ByteCountFormatter.Units] = [.useBytes, .useKB, .useMB, .useGB, .useTB, .usePB, .useEB, .useZB, .useYBOrHigher]
    r.record("contains", units.map { all.contains($0) })
    r.record("unionIsAll", units.reduce(into: ByteCountFormatter.Units()) { $0.formUnion($1) } == all)
}
