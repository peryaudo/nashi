// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_decode_missing_key_debug_description(_ r: Recorder) {
    struct Item: Decodable {
        var name: String
        var count: Int
    }
    var description = "decoded"
    do {
        _ = try JSONDecoder().decode(Item.self, from: Data(#"{"name": "x"}"#.utf8))
    } catch DecodingError.keyNotFound(_, let context) {
        description = context.debugDescription
    } catch {
        description = "other error"
    }
    r.record("debugDescription", description)
}
