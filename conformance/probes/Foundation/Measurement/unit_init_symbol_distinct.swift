// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_unit_init_symbol_distinct(_ r: Recorder) {
    let first = Unit(symbol: "pts")
    let second = Unit(symbol: "pts")
    r.record("identical", first === second)
    r.record("isEqual", first.isEqual(second))
    r.record("hashEqual", first.hash == second.hash)
}
