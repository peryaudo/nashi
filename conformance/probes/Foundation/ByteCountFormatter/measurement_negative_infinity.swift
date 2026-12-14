// SPDX-License-Identifier: Apache-2.0
// U25: a negative infinite byte value.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_measurement_negative_infinity(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .binary
    func text(_ value: Double, _ unit: UnitInformationStorage) -> String {
        f.string(from: Measurement(value: value, unit: unit))
    }
    r.record("text", [text(-.infinity, .bytes)])
}
