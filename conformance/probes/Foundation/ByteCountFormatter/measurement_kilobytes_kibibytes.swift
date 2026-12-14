// SPDX-License-Identifier: Apache-2.0
// U24: string(from:) with kilobytes and kibibytes.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_measurement_kilobytes_kibibytes(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .decimal
    func text(_ value: Double, _ unit: UnitInformationStorage) -> String {
        f.string(from: Measurement(value: value, unit: unit))
    }
    r.record("kilo", [text(0, .kilobytes), text(1, .kilobytes), text(1.5, .kilobytes), text(1024, .kilobytes)])
    r.record("kibi", [text(0, .kibibytes), text(1, .kibibytes), text(1.5, .kibibytes), text(1000, .kibibytes)])
    f.countStyle = .binary
    r.record("kiloBinary", [text(1.024, .kilobytes)])
    r.record("kibiBinary", [text(1, .kibibytes)])
}
