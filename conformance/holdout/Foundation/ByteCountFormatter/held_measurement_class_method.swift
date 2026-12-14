// SPDX-License-Identifier: Apache-2.0
// string(from:countStyle:) with other values.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_held_measurement_class_method(_ r: Recorder) {
    let styles: [ByteCountFormatter.CountStyle] = [.binary, .decimal, .memory, .file]
    r.record("text", styles.map { ByteCountFormatter.string(from: Measurement(value: 2.5, unit: UnitInformationStorage.mebibytes), countStyle: $0) })
    r.record("small", styles.map { ByteCountFormatter.string(from: Measurement(value: 20, unit: UnitInformationStorage.bits), countStyle: $0) })
}
