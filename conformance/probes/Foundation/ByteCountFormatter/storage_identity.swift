// SPDX-License-Identifier: Apache-2.0
// U31: whether two reads of each class property give one object.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_storage_identity(_ r: Recorder) {
    let first: [UnitInformationStorage] = [
        .bits, .nibbles, .bytes, .kibibits, .kibibytes, .mebibits,
        .mebibytes, .gibibits, .gibibytes, .tebibits, .tebibytes, .pebibits,
        .pebibytes, .exbibits, .exbibytes, .zebibits, .zebibytes, .yobibits,
        .yobibytes, .kilobits, .kilobytes, .megabits, .megabytes, .gigabits,
        .gigabytes, .terabits, .terabytes, .petabits, .petabytes, .exabits,
        .exabytes, .zettabits, .zettabytes, .yottabits, .yottabytes,
    ]
    let second: [UnitInformationStorage] = [
        .bits, .nibbles, .bytes, .kibibits, .kibibytes, .mebibits,
        .mebibytes, .gibibits, .gibibytes, .tebibits, .tebibytes, .pebibits,
        .pebibytes, .exbibits, .exbibytes, .zebibits, .zebibytes, .yobibits,
        .yobibytes, .kilobits, .kilobytes, .megabits, .megabytes, .gigabits,
        .gigabytes, .terabits, .terabytes, .petabits, .petabytes, .exabits,
        .exabytes, .zettabits, .zettabytes, .yottabits, .yottabytes,
    ]
    r.record("same", zip(first, second).map { $0 === $1 })
}
