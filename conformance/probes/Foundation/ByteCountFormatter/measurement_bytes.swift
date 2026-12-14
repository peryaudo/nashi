// SPDX-License-Identifier: Apache-2.0
// U24: string(from:) with integral byte values.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_measurement_bytes(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .decimal
    func text(_ value: Double, _ unit: UnitInformationStorage) -> String {
        f.string(from: Measurement(value: value, unit: unit))
    }
    r.record("text", [text(0, .bytes), text(1, .bytes), text(1024, .bytes), text(1500, .bytes), text(1_000_000, .bytes), text(-1, .bytes), text(-1500, .bytes)])
}
