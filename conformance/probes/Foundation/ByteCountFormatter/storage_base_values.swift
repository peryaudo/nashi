// SPDX-License-Identifier: Apache-2.0
// U30: baseUnitValue(fromValue: 1) and the value in bits of each unit.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_storage_base_values(_ r: Recorder) {
    let units: [UnitInformationStorage] = [
        .bits, .nibbles, .bytes, .kibibits, .kibibytes, .mebibits,
        .mebibytes, .gibibits, .gibibytes, .tebibits, .tebibytes, .pebibits,
        .pebibytes, .exbibits, .exbibytes, .zebibits, .zebibytes, .yobibits,
        .yobibytes, .kilobits, .kilobytes, .megabits, .megabytes, .gigabits,
        .gigabytes, .terabits, .terabytes, .petabits, .petabytes, .exabits,
        .exabytes, .zettabits, .zettabytes, .yottabits, .yottabytes,
    ]
    r.record("base", units.map { $0.converter.baseUnitValue(fromValue: 1) })
    r.record("bits", units.map { Measurement(value: 1, unit: $0).converted(to: .bits).value })
}
