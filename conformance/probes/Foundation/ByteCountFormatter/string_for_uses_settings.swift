// SPDX-License-Identifier: Apache-2.0
// string(for:) applies the receiver's settings.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_string_for_uses_settings(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .binary
    f.includesActualByteCount = true
    f.allowedUnits = .useKB
    r.record("number", f.string(for: NSNumber(value: 3_000_000)))
    r.record("measurement", f.string(for: NSMeasurement(doubleValue: 3, unit: UnitInformationStorage.mebibytes)))
}
