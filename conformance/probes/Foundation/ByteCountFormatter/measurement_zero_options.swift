// SPDX-License-Identifier: Apache-2.0
// Zero measurements with nonnumeric formatting on and off.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_measurement_zero_options(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .decimal
    func text(_ value: Double, _ unit: UnitInformationStorage) -> String {
        f.string(from: Measurement(value: value, unit: unit))
    }
    r.record("on", [text(0, .kilobytes), text(0, .bits)])
    f.allowsNonnumericFormatting = false
    r.record("off", [text(0, .kilobytes), text(0, .bits)])
}
