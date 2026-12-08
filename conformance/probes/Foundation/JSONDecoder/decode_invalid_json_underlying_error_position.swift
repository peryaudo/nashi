// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_decode_invalid_json_underlying_error_position(_ r: Recorder) {
    let inputs: [String] = ["[1 2]", "[1, 2", "}", "{\"a\" 1}", "[1,]"]
    for (index, text) in inputs.enumerated() {
        var recorded: [Any] = ["decoded"]
        do {
            _ = try JSONDecoder().decode([Int].self, from: Data(text.utf8))
        } catch DecodingError.dataCorrupted(let context) {
            if let underlying = context.underlyingError {
                let error = underlying as NSError
                let info = error.userInfo
                recorded = ["dataCorrupted", error.domain, error.code, info.keys.sorted(),
                            info["NSDebugDescription"].map { String(describing: $0) } ?? "none",
                            info["NSJSONSerializationErrorIndex"].map { String(describing: $0) } ?? "none"]
            } else {
                recorded = ["dataCorrupted", "no underlying error"]
            }
        } catch {
            recorded = ["other error"]
        }
        r.record("input" + String(index), recorded)
    }
}
