// SPDX-License-Identifier: Apache-2.0
// U27: string(from:) follows the receiver's countStyle.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_measurement_uses_receiver_style(_ r: Recorder) {
    let f = ByteCountFormatter()
    func text(_ value: Double, _ unit: UnitInformationStorage) -> String {
        f.string(from: Measurement(value: value, unit: unit))
    }
    var out: [String] = []
    for style: ByteCountFormatter.CountStyle in [.file, .memory, .decimal, .binary] {
        f.countStyle = style
        out.append(text(1024, .bytes))
    }
    r.record("text", out)
}
