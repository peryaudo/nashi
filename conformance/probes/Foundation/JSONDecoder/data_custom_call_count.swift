// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_data_custom_call_count(_ r: Recorder) {
    final class Log: @unchecked Sendable {
        var entries: [String] = []
    }
    struct Mixed: Decodable {
        var first: Data
        var label: String
        var rest: [Data]
    }
    let log = Log()
    let decoder = JSONDecoder()
    decoder.dataDecodingStrategy = .custom { _ in
        log.entries.append("call")
        return Data()
    }
    _ = try? decoder.decode(Mixed.self, from: Data(#"{"first": 1, "label": "x", "rest": [2, 3]}"#.utf8))
    r.record("calls", log.entries.count)
}
