// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_key_useDefaultKeys_after_snake(_ r: Recorder) {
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
    decoder.keyDecodingStrategy = .convertFromSnakeCase
    decoder.keyDecodingStrategy = .useDefaultKeys
    let json = #"{"user_id": 1, "display_name": "a"}"#
    r.record("outcome", attempt {
        _ = try decoder.decode(User.self, from: Data(json.utf8))
        return "decoded"
    })
}
