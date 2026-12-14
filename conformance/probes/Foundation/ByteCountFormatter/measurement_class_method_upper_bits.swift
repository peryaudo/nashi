// SPDX-License-Identifier: Apache-2.0
// U33: string(from:countStyle:) with styles of raw value 1 and 2^32 + 1.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_measurement_class_method_upper_bits(_ r: Recorder) {
    let raws: [Int] = [1, (1 << 32) + 1]
    let values: [Double] = [1000, 1024, 1_000_000, 1_048_576]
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
