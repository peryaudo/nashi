// SPDX-License-Identifier: Apache-2.0
// U26: string(from:countStyle:), memory style.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_measurement_class_method_memory(_ r: Recorder) {
    func text(_ value: Double, _ unit: UnitInformationStorage) -> String {
        ByteCountFormatter.string(from: Measurement(value: value, unit: unit), countStyle: .memory)
    }
    r.record("text", [text(0, .bytes), text(1, .bytes), text(1024, .bytes), text(1500, .kilobytes), text(0.5, .bytes), text(12, .bits), text(-1, .bytes)])
}
