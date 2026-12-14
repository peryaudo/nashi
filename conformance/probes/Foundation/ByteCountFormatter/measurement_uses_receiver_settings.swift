// SPDX-License-Identifier: Apache-2.0
// string(from:) with allowedUnits, parts and actual byte count.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_measurement_uses_receiver_settings(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .decimal
    f.allowedUnits = .useKB
    func text(_ value: Double, _ unit: UnitInformationStorage) -> String {
        f.string(from: Measurement(value: value, unit: unit))
    }
    r.record("kb", [text(2, .megabytes)])
    f.includesActualByteCount = true
    r.record("actual", [text(2, .megabytes)])
    f.includesUnit = false
    r.record("noUnit", [text(2, .megabytes)])
}
