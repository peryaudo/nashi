// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_key_snake_missing_key_debug_description(_ r: Recorder) {
    struct User: Decodable {
        var userId: Int
        var displayName: String
    }
    let decoder = JSONDecoder()
    decoder.keyDecodingStrategy = .convertFromSnakeCase
    var description = "decoded"
    do {
        _ = try decoder.decode(User.self, from: Data(#"{"user_id": 1}"#.utf8))
    } catch DecodingError.keyNotFound(_, let context) {
        description = context.debugDescription
    } catch {
        description = "other error"
    }
    r.record("debugDescription", description)
}
