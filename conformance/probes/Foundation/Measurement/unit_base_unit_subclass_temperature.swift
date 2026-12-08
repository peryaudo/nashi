// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

final class MyTemperature: UnitTemperature, @unchecked Sendable {}

func probe_Foundation_Measurement_unit_base_unit_subclass_temperature(_ r: Recorder) {
    let base = MyTemperature.baseUnit()
    r.record("symbol", base.symbol)
    r.record("isBase", base.isEqual(UnitTemperature.kelvin))
}
