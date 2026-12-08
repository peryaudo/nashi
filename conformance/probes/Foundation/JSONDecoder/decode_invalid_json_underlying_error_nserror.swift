// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_decode_invalid_json_underlying_error_nserror(_ r: Recorder) {
    var recorded: [Any] = ["decoded"]
    do {
        _ = try JSONDecoder().decode([Int].self, from: Data("[1, 2".utf8))
    } catch DecodingError.dataCorrupted(let context) {
        if let underlying = context.underlyingError {
            let error = underlying as NSError
            recorded = ["dataCorrupted", error.domain, error.code, error.userInfo.keys.sorted()]
        } else {
            recorded = ["dataCorrupted", "no underlying error"]
        }
    } catch {
        recorded = ["other error"]
    }
    r.record("outcome", recorded)
}
