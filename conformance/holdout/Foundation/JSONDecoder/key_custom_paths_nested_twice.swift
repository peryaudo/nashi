// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_key_custom_paths_nested_twice(_ r: Recorder) {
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
    struct C: Decodable {
        var v: Int
    }
    struct B: Decodable {
        var c: C
    }
    struct A: Decodable {
        var b: B
    }
    let log = Log()
    let decoder = JSONDecoder()
    decoder.keyDecodingStrategy = .custom { keys in
        log.entries.append(keys.map { $0.stringValue }.joined(separator: "/"))
        return keys[keys.count - 1]
    }
    _ = try? decoder.decode(A.self, from: Data(#"{"b": {"c": {"v": 1}}}"#.utf8))
    r.record("paths", Set(log.entries).sorted())
}
