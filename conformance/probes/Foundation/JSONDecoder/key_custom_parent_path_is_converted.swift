// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_key_custom_parent_path_is_converted(_ r: Recorder) {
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
    struct Inner: Decodable {
        var z: Int
    }
    struct Outer: Decodable {
        var B: Inner
    }
    let log = Log()
    let decoder = JSONDecoder()
    decoder.keyDecodingStrategy = .custom { keys in
        log.entries.append(keys.map { $0.stringValue }.joined(separator: "/"))
        return AnyKey(stringValue: keys[keys.count - 1].stringValue.uppercased())!
    }
    _ = try? decoder.decode(Outer.self, from: Data(#"{"b": {"z": 2}}"#.utf8))
    r.record("paths", Set(log.entries).sorted())
}
