// SPDX-License-Identifier: Apache-2.0
// Units of the dimension compare by what they are, and are Dimensions.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_storage_equality(_ r: Recorder) {
    let units: [UnitInformationStorage] = [
        .bits, .nibbles, .bytes, .kibibits, .kibibytes, .mebibits,
        .mebibytes, .gibibits, .gibibytes, .tebibits, .tebibytes, .pebibits,
        .pebibytes, .exbibits, .exbibytes, .zebibits, .zebibytes, .yobibits,
        .yobibytes, .kilobits, .kilobytes, .megabits, .megabytes, .gigabits,
        .gigabytes, .terabits, .terabytes, .petabits, .petabytes, .exabits,
        .exabytes, .zettabits, .zettabytes, .yottabits, .yottabytes,
    ]
    r.record("equalToBytes", units.map { $0 == UnitInformationStorage.bytes })
    let bytes: Unit = UnitInformationStorage.bytes
    r.record("isDimension", bytes is Dimension)
}
