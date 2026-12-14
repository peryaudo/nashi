// SPDX-License-Identifier: Apache-2.0
// U24: string(from:) with fractional byte values.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_measurement_fractional_bytes(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .decimal
    func text(_ value: Double, _ unit: UnitInformationStorage) -> String {
        f.string(from: Measurement(value: value, unit: unit))
    }
    r.record("text", [text(0.5, .bytes), text(1.5, .bytes), text(0.001, .bytes), text(999.5, .bytes), text(1500.9, .bytes), text(-0.5, .bytes)])
}
