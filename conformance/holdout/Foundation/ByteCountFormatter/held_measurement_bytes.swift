// SPDX-License-Identifier: Apache-2.0
// string(from:) with other byte values.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_held_measurement_bytes(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .memory
    func text(_ value: Double, _ unit: UnitInformationStorage) -> String {
        f.string(from: Measurement(value: value, unit: unit))
    }
    r.record("text", [text(2, .bytes), text(-4096, .bytes), text(0.25, .bytes), text(2.75, .bytes), text(3_000_000, .bytes)])
}
