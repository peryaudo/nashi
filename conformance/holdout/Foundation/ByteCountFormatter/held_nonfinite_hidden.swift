// SPDX-License-Identifier: Apache-2.0
// Non-finite kilobyte values with one part hidden.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_held_nonfinite_hidden(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .binary
    let values: [Double] = [.nan, .infinity, -.infinity]
    func texts() -> [String] {
        values.map { f.string(from: Measurement(value: $0, unit: UnitInformationStorage.kilobytes)) }
    }
    f.includesUnit = false
    r.record("noUnit", texts())
    f.includesUnit = true
    f.includesCount = false
    r.record("noCount", texts())
}
