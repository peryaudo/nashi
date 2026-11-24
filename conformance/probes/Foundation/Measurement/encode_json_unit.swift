// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_encode_json_unit(_ r: Recorder) {
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.sortedKeys]
    let data = try? encoder.encode(Measurement(value: 3, unit: Unit(symbol: "widget")))
    r.record("json", data.flatMap { String(data: $0, encoding: .utf8) })
}
