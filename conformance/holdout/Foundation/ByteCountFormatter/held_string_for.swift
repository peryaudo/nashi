// SPDX-License-Identifier: Apache-2.0
// string(for:) with other objects.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_held_string_for(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .memory
    f.zeroPadsFractionDigits = true
    r.record("number", f.string(for: NSNumber(value: -5_242_880)))
    r.record("int", f.string(for: 0))
    r.record("fraction", f.string(for: NSNumber(value: 2047.75)))
    r.record("measurement", f.string(for: NSMeasurement(doubleValue: 5, unit: UnitInformationStorage.megabits)))
    r.record("dictionary", f.string(for: ["a": 1]))
}
