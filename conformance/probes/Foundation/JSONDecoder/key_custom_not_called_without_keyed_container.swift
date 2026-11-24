// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_key_custom_not_called_without_keyed_container(_ r: Recorder) {
    struct AnyKey: CodingKey {
        var stringValue: String
        var intValue: Int?
        init?(stringValue: String) {
            self.stringValue = stringValue
            self.intValue = nil
        }
        init?(intValue: Int) {
            self.stringValue = String(intValue)
            self.intValue = intValue
        }
    }
    final class Log: @unchecked Sendable {
        var entries: [String] = []
    }
    let log = Log()
    let decoder = JSONDecoder()
    decoder.keyDecodingStrategy = .custom { keys in
        log.entries.append(keys[keys.count - 1].stringValue)
        return keys[keys.count - 1]
    }
    _ = try? decoder.decode([Int].self, from: Data("[1, 2, 3]".utf8))
    r.record("calls", log.entries.count)
}
