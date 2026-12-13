// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_unit_init_symbol_long(_ r: Recorder) {
    let unit = Unit(symbol: String(repeating: "x", count: 10_000))
    r.record("count", unit.symbol.count)
}
