// SPDX-License-Identifier: Apache-2.0
// U30: the linear converter of each of the 35 units.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_storage_coefficients(_ r: Recorder) {
    let units: [UnitInformationStorage] = [
        .bits, .nibbles, .bytes, .kibibits, .kibibytes, .mebibits,
        .mebibytes, .gibibits, .gibibytes, .tebibits, .tebibytes, .pebibits,
        .pebibytes, .exbibits, .exbibytes, .zebibits, .zebibytes, .yobibits,
        .yobibytes, .kilobits, .kilobytes, .megabits, .megabytes, .gigabits,
        .gigabytes, .terabits, .terabytes, .petabits, .petabytes, .exabits,
        .exabytes, .zettabits, .zettabytes, .yottabits, .yottabytes,
    ]
    let converters = units.map { $0.converter as? UnitConverterLinear }
    r.record("coefficient", converters.map { $0?.coefficient })
    r.record("constant", converters.map { $0?.constant })
}
