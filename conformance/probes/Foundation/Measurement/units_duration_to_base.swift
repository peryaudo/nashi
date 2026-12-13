// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private func bits(_ x: Double) -> String { x.isNaN ? "nan" : String(x.bitPattern, radix: 16) }

func probe_Foundation_Measurement_units_duration_to_base(_ r: Recorder) {
    let units: [(String, UnitDuration)] = [
        ("hours", UnitDuration.hours),
        ("minutes", UnitDuration.minutes),
        ("seconds", UnitDuration.seconds),
        ("milliseconds", UnitDuration.milliseconds),
        ("microseconds", UnitDuration.microseconds),
        ("nanoseconds", UnitDuration.nanoseconds),
        ("picoseconds", UnitDuration.picoseconds),
    ]
    for (name, unit) in units {
        r.record(name, bits(Measurement(value: 3, unit: unit).converted(to: UnitDuration.seconds).value))
    }
}
