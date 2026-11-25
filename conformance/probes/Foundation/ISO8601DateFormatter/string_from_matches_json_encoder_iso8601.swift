// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_string_from_matches_json_encoder_iso8601(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "GMT")!
    let date = Date(timeIntervalSinceReferenceDate: 487526400)
    let encoder = JSONEncoder()
    encoder.dateEncodingStrategy = .iso8601
    let json = (try? encoder.encode([date])).flatMap { String(data: $0, encoding: .utf8) }
    r.record("formatter", f.string(from: date))
    r.record("json", json)
}
