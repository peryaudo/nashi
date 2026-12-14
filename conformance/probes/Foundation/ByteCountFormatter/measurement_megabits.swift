// SPDX-License-Identifier: Apache-2.0
// U24: string(from:) with megabits and larger units.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_measurement_megabits(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .decimal
    func text(_ value: Double, _ unit: UnitInformationStorage) -> String {
        f.string(from: Measurement(value: value, unit: unit))
    }
    r.record("text", [text(1, .megabits), text(8, .gigabytes), text(1, .tebibytes), text(2, .petabits), text(1, .exbibytes)])
}
