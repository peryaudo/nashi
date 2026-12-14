// SPDX-License-Identifier: Apache-2.0
// U26: the measurement method against the byte-count method.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_measurement_class_matches_byte_count(_ r: Recorder) {
    let styles: [ByteCountFormatter.CountStyle] = [.file, .memory, .decimal, .binary]
    var same: [Bool] = []
    for style in styles {
        for count: Int64 in [0, 1, 1023, 1_234_567, -4096] {
            let measurement = Measurement(value: Double(count), unit: UnitInformationStorage.bytes)
            same.append(ByteCountFormatter.string(from: measurement, countStyle: style) == ByteCountFormatter.string(fromByteCount: count, countStyle: style))
        }
    }
    r.record("same", same)
}
