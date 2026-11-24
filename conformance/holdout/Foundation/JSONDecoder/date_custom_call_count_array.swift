// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_date_custom_call_count_array(_ r: Recorder) {
    final class Log: @unchecked Sendable {
        var entries: [String] = []
    }
    let log = Log()
    let decoder = JSONDecoder()
    decoder.dateDecodingStrategy = .custom { _ in
        log.entries.append("call")
        return Date(timeIntervalSince1970: 0)
    }
    _ = try? decoder.decode([Date].self, from: Data("[1, 2, 3, 4, 5]".utf8))
    r.record("calls", log.entries.count)
}
