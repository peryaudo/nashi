// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_container_unkeyed_failed_decode_keeps_index(_ r: Recorder) {
    struct Probe: Decodable {
        var facts: [String]
        init(from decoder: any Decoder) throws {
            var container = try decoder.unkeyedContainer()
            let number = try? container.decode(Int.self)
            facts = ["number " + String(number ?? -1), "index " + String(container.currentIndex)]
            facts.append("text " + (try container.decode(String.self)))
            facts.append("index " + String(container.currentIndex))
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
        try JSONDecoder().decode(Probe.self, from: Data(#"["a", "b"]"#.utf8)).facts
    })
}
