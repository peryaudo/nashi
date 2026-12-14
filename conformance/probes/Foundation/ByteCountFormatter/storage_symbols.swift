// SPDX-License-Identifier: Apache-2.0
// U31: the symbol of each of the 35 units.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_storage_symbols(_ r: Recorder) {
    let units: [UnitInformationStorage] = [
        .bits, .nibbles, .bytes, .kibibits, .kibibytes, .mebibits,
        .mebibytes, .gibibits, .gibibytes, .tebibits, .tebibytes, .pebibits,
        .pebibytes, .exbibits, .exbibytes, .zebibits, .zebibytes, .yobibits,
        .yobibytes, .kilobits, .kilobytes, .megabits, .megabytes, .gigabits,
        .gigabytes, .terabits, .terabytes, .petabits, .petabytes, .exabits,
        .exabytes, .zettabits, .zettabytes, .yottabits, .yottabytes,
    ]
    r.record("symbol", units.map { $0.symbol })
}
