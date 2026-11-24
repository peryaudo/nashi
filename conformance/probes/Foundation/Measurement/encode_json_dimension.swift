// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_encode_json_dimension(_ r: Recorder) {
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.sortedKeys]
    let data = try? encoder.encode(Measurement(value: 2.5, unit: UnitLength.kilometers))
    r.record("json", data.flatMap { String(data: $0, encoding: .utf8) })
}
