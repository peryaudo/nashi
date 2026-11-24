// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_codable_json_shape_absolute_other(_ r: Recorder) {
    guard let u = URL(string: "https://example.org/x%20y") else {
        r.record("parsed", false)
        return
    }
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]
    guard let data = try? encoder.encode([u]), let json = String(data: data, encoding: .utf8) else {
        r.record("encoded", false)
        return
    }
    r.record("json", json)
}
