// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_container_unkeyed_count_and_end(_ r: Recorder) {
    struct Probe: Decodable {
        var facts: [String]
        init(from decoder: any Decoder) throws {
            var container = try decoder.unkeyedContainer()
            facts = ["count " + String(container.count ?? -1), "index " + String(container.currentIndex), "end " + String(container.isAtEnd)]
            _ = try container.decode(Int.self)
            facts.append("index " + String(container.currentIndex))
            _ = try container.decode(Int.self)
            facts.append("end " + String(container.isAtEnd))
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
        try JSONDecoder().decode(Probe.self, from: Data("[10, 20]".utf8)).facts
    })
}
