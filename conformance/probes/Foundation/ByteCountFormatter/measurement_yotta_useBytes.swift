// SPDX-License-Identifier: Apache-2.0
// U25: 1e20 yottabytes with only bytes allowed.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_measurement_yotta_useBytes(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .decimal
    f.allowedUnits = .useBytes
    func text(_ value: Double, _ unit: UnitInformationStorage) -> String {
        f.string(from: Measurement(value: value, unit: unit))
    }
    r.record("text", [text(1e20, .yottabytes)])
}
