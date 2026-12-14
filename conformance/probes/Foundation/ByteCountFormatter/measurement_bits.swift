// SPDX-License-Identifier: Apache-2.0
// U24: string(from:) with bits and nibbles.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_measurement_bits(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .decimal
    func text(_ value: Double, _ unit: UnitInformationStorage) -> String {
        f.string(from: Measurement(value: value, unit: unit))
    }
    r.record("bits", [text(0, .bits), text(4, .bits), text(8, .bits), text(12, .bits), text(8000, .bits), text(1, .bits)])
    r.record("nibbles", [text(1, .nibbles), text(2, .nibbles), text(3, .nibbles), text(2000, .nibbles)])
}
