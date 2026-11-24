// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_decode_invalid_json_underlying_error(_ r: Recorder) {
    var recorded: [Any] = ["decoded"]
    do {
        _ = try JSONDecoder().decode([Int].self, from: Data("[1, 2".utf8))
    } catch DecodingError.dataCorrupted(let context) {
        recorded = ["dataCorrupted", context.codingPath.count, context.underlyingError != nil]
    } catch {
        recorded = ["other error"]
    }
    r.record("outcome", recorded)
}
