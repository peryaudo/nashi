// SPDX-License-Identifier: Apache-2.0
// The measurement class method with another style above the low 32 bits.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_held_measurement_upper_bits(_ r: Recorder) {
    let raws: [Int] = [(5 << 32) + 3]
    let values: [Double] = [1001, 999_999, 5_000_000]
    for (index, raw) in raws.enumerated() {
        guard let style = ByteCountFormatter.CountStyle(rawValue: raw) else {
            r.record("made\(index)", false)
            continue
        }
        r.record("styleRaw\(index)", style.rawValue)
        r.record("text\(index)", values.map {
            ByteCountFormatter.string(from: Measurement(value: $0, unit: UnitInformationStorage.bytes), countStyle: style)
        })
    }
}
