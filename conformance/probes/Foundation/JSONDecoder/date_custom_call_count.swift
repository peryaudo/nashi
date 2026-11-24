// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_date_custom_call_count(_ r: Recorder) {
    final class Log: @unchecked Sendable {
        var entries: [String] = []
    }
    struct Mixed: Decodable {
        var first: Date
        var label: String
        var rest: [Date]
    }
    let log = Log()
    let decoder = JSONDecoder()
    decoder.dateDecodingStrategy = .custom { _ in
        log.entries.append("call")
        return Date(timeIntervalSince1970: 0)
    }
    _ = try? decoder.decode(Mixed.self, from: Data(#"{"first": 1, "label": "x", "rest": [2, 3]}"#.utf8))
    r.record("calls", log.entries.count)
}
