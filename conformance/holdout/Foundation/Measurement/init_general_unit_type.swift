// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_init_general_unit_type(_ r: Recorder) {
    let duration = Measurement<Dimension>(value: 90, unit: UnitDuration.seconds)
    r.record("value", duration.value)
    r.record("symbol", duration.unit.symbol)
    r.record("isDuration", duration.unit is UnitDuration)
}
