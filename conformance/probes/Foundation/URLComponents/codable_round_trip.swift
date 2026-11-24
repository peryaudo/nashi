// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLComponents_codable_round_trip(_ r: Recorder) {
    guard let c = URLComponents(string: "https://user:pass@example.com:8443/a/b%20c?q=1&r=two%20words#frag%2Fx") else {
        r.record("parsed", false)
        return
    }
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.sortedKeys, .withoutEscapingSlashes]
    guard let data = try? encoder.encode(c), let json = String(data: data, encoding: .utf8) else {
        r.record("encoded", false)
        return
    }
    let decoded = try? JSONDecoder().decode(URLComponents.self, from: data)
    r.record("equal", decoded == c)
    r.record("string", decoded?.string)
}
