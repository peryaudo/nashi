// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_codable_json_shape_empty(_ r: Recorder) {
    let c = URLComponents()
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]
    guard let data = try? encoder.encode(c), let json = String(data: data, encoding: .utf8) else {
        r.record("encoded", false)
        return
    }
    r.record("json", json)
}
