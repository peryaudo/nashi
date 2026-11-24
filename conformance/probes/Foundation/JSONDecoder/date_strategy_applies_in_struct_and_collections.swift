// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_date_strategy_applies_in_struct_and_collections(_ r: Recorder) {
    struct Holder: Decodable {
        var at: Date
        var list: [Date]
        var map: [String: Date]
        var maybe: Date?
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
    let decoder = JSONDecoder()
    decoder.dateDecodingStrategy = .secondsSince1970
    let json = #"{"at": 60, "list": [120], "map": {"k": 180}, "maybe": 240}"#
    r.record("outcome", attempt {
        let value = try decoder.decode(Holder.self, from: Data(json.utf8))
        return [value.at, value.list[0], value.map["k"] ?? value.at, value.maybe ?? value.at].map { $0.timeIntervalSince1970 }
    })
}
