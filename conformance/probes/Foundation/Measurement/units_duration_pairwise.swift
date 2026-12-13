// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func bits(_ x: Double) -> String { x.isNaN ? "nan" : String(x.bitPattern, radix: 16) }

func probe_Foundation_Measurement_units_duration_pairwise(_ r: Recorder) {
    let pairs: [(String, Double, UnitDuration, UnitDuration)] = [
        ("hoursTominutes", 1, UnitDuration.hours, UnitDuration.minutes),
        ("minutesTomilliseconds", 1, UnitDuration.minutes, UnitDuration.milliseconds),
        ("millisecondsTomicroseconds", 1, UnitDuration.milliseconds, UnitDuration.microseconds),
        ("nanosecondsTopicoseconds", 1, UnitDuration.nanoseconds, UnitDuration.picoseconds),
        ("secondsTomilliseconds", 1, UnitDuration.seconds, UnitDuration.milliseconds),
    ]
    for (name, value, from, to) in pairs {
        r.record(name, bits(Measurement(value: value, unit: from).converted(to: to).value))
    }
}
