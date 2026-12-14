// SPDX-License-Identifier: Apache-2.0
// U25: Int64.max bytes as a Double.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_measurement_int64_max_double(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .decimal
    func text(_ value: Double, _ unit: UnitInformationStorage) -> String {
        f.string(from: Measurement(value: value, unit: unit))
    }
    r.record("text", [text(Double(Int64.max), .bytes)])
}
