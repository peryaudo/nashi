// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_container_coding_path_index_key(_ r: Recorder) {
    struct Leaf: Decodable {
        var facts: [String]
        init(from decoder: any Decoder) throws {
            facts = decoder.codingPath.map { $0.stringValue + " " + String($0.intValue ?? -1) }
        }
    }
    func attempt(_ body: () throws -> Any) -> Any {
        func path(_ context: DecodingError.Context) -> String {
            "[" + context.codingPath.map { $0.stringValue }.joined(separator: "/") + "]"
        }
        do {
            return try body()
        } catch DecodingError.keyNotFound(let key, let context) {
            return "keyNotFound " + key.stringValue + " " + path(context)
        } catch DecodingError.typeMismatch(let type, let context) {
            return "typeMismatch " + String(describing: type) + " " + path(context)
        } catch DecodingError.valueNotFound(let type, let context) {
            return "valueNotFound " + String(describing: type) + " " + path(context)
        } catch DecodingError.dataCorrupted(let context) {
            return "dataCorrupted " + path(context)
        } catch {
            return "other error " + String(describing: type(of: error))
        }
    }
    r.record("outcome", attempt {
        try JSONDecoder().decode([Leaf].self, from: Data("[0, 0, 0]".utf8)).map { $0.facts }
    })
}
