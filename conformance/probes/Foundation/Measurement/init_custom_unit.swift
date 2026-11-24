// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_init_custom_unit(_ r: Recorder) {
    let widgets = Measurement(value: 12.5, unit: Unit(symbol: "widget"))
    r.record("value", widgets.value)
    r.record("symbol", widgets.unit.symbol)
}
