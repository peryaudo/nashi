// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_compile_units_duration(_ r: Recorder) {
    let units: [UnitDuration] = [
        UnitDuration.hours,
        UnitDuration.minutes,
        UnitDuration.seconds,
        UnitDuration.milliseconds,
        UnitDuration.microseconds,
        UnitDuration.nanoseconds,
        UnitDuration.picoseconds,
    ]
    r.record("count", units.count)
}
