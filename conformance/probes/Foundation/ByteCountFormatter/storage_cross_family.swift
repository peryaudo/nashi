// SPDX-License-Identifier: Apache-2.0
// U32: conversions between binary, decimal and small units.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_storage_cross_family(_ r: Recorder) {
    func convert(_ v: Double, _ from: UnitInformationStorage, _ to: UnitInformationStorage) -> Double {
        Measurement(value: v, unit: from).converted(to: to).value
    }
    r.record("kibiToBytes", convert(1, .kibibytes, .bytes))
    r.record("kiloToKibi", convert(1, .kilobytes, .kibibytes))
    r.record("byteToNibbles", convert(1, .bytes, .nibbles))
    r.record("yobiToYotta", convert(1, .yobibytes, .yottabytes))
    r.record("mebibitsToKilobytes", convert(1, .mebibits, .kilobytes))
}
