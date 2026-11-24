// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_encode_json_optional_property(_ r: Recorder) {
    struct Entry: Encodable {
        let created: Date
        let closed: Date?
    }
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.sortedKeys]
    encoder.dateEncodingStrategy = .deferredToDate
    let open = try? encoder.encode(Entry(created: Date(timeIntervalSince1970: 0), closed: nil))
    let done = try? encoder.encode(Entry(created: Date(timeIntervalSinceReferenceDate: 1), closed: Date(timeIntervalSinceReferenceDate: 2.5)))
    r.record("open", open.flatMap { String(data: $0, encoding: .utf8) })
    r.record("done", done.flatMap { String(data: $0, encoding: .utf8) })
}
