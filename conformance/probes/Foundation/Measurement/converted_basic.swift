// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_converted_basic(_ r: Recorder) {
    let meters = Measurement(value: 1.5, unit: UnitLength.kilometers).converted(to: .meters)
    r.record("value", meters.value)
    r.record("symbol", meters.unit.symbol)
}
