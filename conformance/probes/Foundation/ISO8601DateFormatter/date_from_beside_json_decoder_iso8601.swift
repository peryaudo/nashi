// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_ISO8601DateFormatter_date_from_beside_json_decoder_iso8601(_ r: Recorder) {
    let f = ISO8601DateFormatter()
    f.timeZone = TimeZone(identifier: "GMT")!
    let decoder = JSONDecoder()
    decoder.dateDecodingStrategy = .iso8601
    let decoded = try? decoder.decode([Date].self, from: Data("[\"2016-06-13T09:00:00-07:00\"]".utf8))
    r.record("formatter", f.date(from: "2016-06-13T09:00:00-07:00")?.timeIntervalSinceReferenceDate)
    r.record("decoder", decoded?.first?.timeIntervalSinceReferenceDate)
}
