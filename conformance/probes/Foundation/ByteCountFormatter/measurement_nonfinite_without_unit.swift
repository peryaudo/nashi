// SPDX-License-Identifier: Apache-2.0
// Non-finite byte values when only the number is shown.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_measurement_nonfinite_without_unit(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .decimal
    f.includesUnit = false
    let values: [Double] = [.infinity, -.infinity, .nan]
    r.record("text", values.map { f.string(from: Measurement(value: $0, unit: UnitInformationStorage.bytes)) })
}
