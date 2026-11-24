// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_unit_empty_symbol(_ r: Recorder) {
    let bare = Measurement(value: 1, unit: Unit(symbol: ""))
    r.record("symbol", bare.unit.symbol)
    r.record("value", bare.value)
}
