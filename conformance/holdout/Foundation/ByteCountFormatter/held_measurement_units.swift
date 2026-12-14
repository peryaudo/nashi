// SPDX-License-Identifier: Apache-2.0
// string(from:) with other units.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_held_measurement_units(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .binary
    func text(_ value: Double, _ unit: UnitInformationStorage) -> String {
        f.string(from: Measurement(value: value, unit: unit))
    }
    r.record("text", [text(3, .mebibytes), text(20, .bits), text(5, .nibbles), text(7, .kilobits), text(2.5, .gigabytes), text(1, .tebibits)])
}
