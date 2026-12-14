// SPDX-License-Identifier: Apache-2.0
// Conversions between other pairs of units.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_held_storage_conversions(_ r: Recorder) {
    func convert(_ v: Double, _ from: UnitInformationStorage, _ to: UnitInformationStorage) -> Double {
        Measurement(value: v, unit: from).converted(to: to).value
    }
    r.record("gibiToMega", convert(2, .gibibytes, .megabytes))
    r.record("teraToTebibits", convert(5, .terabytes, .tebibits))
    r.record("nibblesToBits", convert(3, .nibbles, .bits))
    r.record("zettaToExbi", convert(1, .zettabytes, .exbibytes))
}
