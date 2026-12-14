// SPDX-License-Identifier: Apache-2.0
// U28: string(for:) of an NSMeasurement in information units.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_string_for_nsmeasurement(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .decimal
    r.record("bytes", f.string(for: NSMeasurement(doubleValue: 1500, unit: UnitInformationStorage.bytes)))
    r.record("kibibytes", f.string(for: NSMeasurement(doubleValue: 2, unit: UnitInformationStorage.kibibytes)))
}
