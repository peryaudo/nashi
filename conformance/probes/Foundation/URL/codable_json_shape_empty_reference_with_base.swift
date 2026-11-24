// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_codable_json_shape_empty_reference_with_base(_ r: Recorder) {
    guard let base = URL(string: "http://example.com/a/b") else {
        r.record("base", false)
        return
    }
    guard let u = URL(string: "", relativeTo: base) else {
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
