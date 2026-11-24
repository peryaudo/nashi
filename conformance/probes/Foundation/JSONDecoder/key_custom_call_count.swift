// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_key_custom_call_count(_ r: Recorder) {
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
    struct Item: Decodable {
        var name: String
        var count: Int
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
    _ = try? decoder.decode(Item.self, from: Data(#"{"name": "n", "count": 1, "unused": true}"#.utf8))
    r.record("calls", log.entries.sorted())
}
