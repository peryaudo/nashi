// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_key_custom_call_count_single_key(_ r: Recorder) {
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
    struct One: Decodable {
        var only: Int
    }
    let log = Log()
    let decoder = JSONDecoder()
    decoder.keyDecodingStrategy = .custom { keys in
        log.entries.append(keys[keys.count - 1].stringValue)
        return keys[keys.count - 1]
    }
    _ = try? decoder.decode(One.self, from: Data(#"{"only": 1}"#.utf8))
    r.record("calls", log.entries.sorted())
}
