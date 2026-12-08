// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_decode_lone_close_brace_underlying_error(_ r: Recorder) {
    let decoder = JSONDecoder()
    var recorded: [Any] = ["decoded"]
    do {
        _ = try decoder.decode([Int].self, from: Data("}".utf8))
    } catch DecodingError.dataCorrupted(let context) {
        recorded = ["dataCorrupted", context.codingPath.count, context.underlyingError != nil]
    } catch {
        recorded = ["other error"]
    }
    r.record("outcome", recorded)
}
