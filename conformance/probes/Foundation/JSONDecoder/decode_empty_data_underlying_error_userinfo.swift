// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_decode_empty_data_underlying_error_userinfo(_ r: Recorder) {
    var recorded: [Any] = ["decoded"]
    do {
        _ = try JSONDecoder().decode([Int].self, from: Data())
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
    r.record("outcome", recorded)
}
