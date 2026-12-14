// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_units_duration_across_units_other_amount(_ r: Recorder) {
    let units: [(name: String, unit: UnitDuration)] = [
        ("hours", .hours),
        ("minutes", .minutes),
        ("seconds", .seconds),
        ("milliseconds", .milliseconds),
        ("microseconds", .microseconds),
        ("nanoseconds", .nanoseconds),
        ("picoseconds", .picoseconds),
    ]
    for index in units.indices {
        let source = units[index]
        let destination = units[(index + 2) % units.count]
        let result = Measurement(value: -0.375, unit: source.unit).converted(to: destination.unit)
        r.record(source.name + "To" + destination.name, String(result.value.bitPattern, radix: 16))
    }
}
