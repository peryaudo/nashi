// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_container_coding_path(_ r: Recorder) {
    struct Leaf: Decodable {
        var path: [String]
        init(from decoder: any Decoder) throws {
            path = decoder.codingPath.map { $0.stringValue }
        }
    }
    struct Root: Decodable {
        var rows: [[String: Leaf]]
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
        try JSONDecoder().decode(Root.self, from: Data(#"{"rows": [{}, {"cell": 1}]}"#.utf8)).rows[1]["cell"]?.path ?? ["<missing>"]
    })
}
