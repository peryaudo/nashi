// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_key_strategy_changes_between_decodes(_ r: Recorder) {
    struct User: Decodable {
        var userId: Int
        var displayName: String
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
    let data = Data(#"{"user_id": 1, "display_name": "a"}"#.utf8)
    decoder.keyDecodingStrategy = .convertFromSnakeCase
    r.record("snake", attempt { try decoder.decode(User.self, from: data).displayName })
    decoder.keyDecodingStrategy = .useDefaultKeys
    r.record("default", attempt { try decoder.decode(User.self, from: data).displayName })
}
