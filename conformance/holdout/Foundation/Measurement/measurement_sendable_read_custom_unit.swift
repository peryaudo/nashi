// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_measurement_sendable_read_custom_unit(_ r: Recorder) {
    let measurement = Measurement(value: -7.25, unit: Unit(symbol: "credits"))
    let read: @Sendable () -> (Double, String) = {
        (measurement.value, measurement.unit.symbol)
    }
    let (value, symbol) = DispatchQueue(label: "measurement.read").sync(execute: read)
    r.record("value", value)
    r.record("symbol", symbol)
}
