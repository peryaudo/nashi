// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_units_duration_milliseconds_convert(_ r: Recorder) {
    let amount = Measurement(value: 1500, unit: UnitDuration.milliseconds).converted(to: .seconds)
    r.record("seconds", amount.value)
    let micro = Measurement(value: 2, unit: UnitDuration.seconds).converted(to: .microseconds)
    r.record("microseconds", micro.value)
}
