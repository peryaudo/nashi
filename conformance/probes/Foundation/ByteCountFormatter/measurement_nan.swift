// SPDX-License-Identifier: Apache-2.0
// U25: a byte value that is not a number.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_measurement_nan(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .decimal
    func text(_ value: Double, _ unit: UnitInformationStorage) -> String {
        f.string(from: Measurement(value: value, unit: unit))
    }
    r.record("text", [text(.nan, .bytes)])
}
