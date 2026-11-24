// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_encode_json_mass(_ r: Recorder) {
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.sortedKeys]
    let data = try? encoder.encode(Measurement(value: -0.5, unit: UnitMass.grams))
    r.record("json", data.flatMap { String(data: $0, encoding: .utf8) })

    let plain = try? encoder.encode(Measurement(value: 1e3, unit: Unit(symbol: "")))
    r.record("plain", plain.flatMap { String(data: $0, encoding: .utf8) })
}
