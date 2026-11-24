// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_codable_json_shape_relative_with_base_other(_ r: Recorder) {
    guard let base = URL(string: "https://example.org/x/y/z") else {
        r.record("base", false)
        return
    }
    guard let u = URL(string: "../e?k", relativeTo: base) else {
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
