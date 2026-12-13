// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private final class Lap: Unit, @unchecked Sendable {}

func probe_Foundation_Measurement_unit_init_symbol_twin(_ r: Recorder) {
    let first = Lap(symbol: "lap")
    let second = Lap(symbol: "lap")
    r.record("identical", first === second)
    r.record("isEqual", first.isEqual(second))
    r.record("hashEqual", first.hash == second.hash)
    r.record("isSubclass", type(of: second) == Lap.self)
    r.record("count", Unit(symbol: String(repeating: "ab", count: 3_000)).symbol.count)
}
