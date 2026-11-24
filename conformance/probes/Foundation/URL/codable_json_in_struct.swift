// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_codable_json_in_struct(_ r: Recorder) {
    guard let u = URL(string: "http://example.com/a") else {
        r.record("parsed", false)
        return
    }
    struct Box: Codable {
        var link: URL
        var other: URL?
    }
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]
    guard let data = try? encoder.encode(Box(link: u, other: nil)), let json = String(data: data, encoding: .utf8) else {
        r.record("encoded", false)
        return
    }
    r.record("json", json)
}
