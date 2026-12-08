// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_decode_invalid_utf8_underlying_error(_ r: Recorder) {
    let decoder = JSONDecoder()
    var recorded: [Any] = ["decoded"]
    do {
        _ = try decoder.decode([String].self, from: Data([0x5B, 0x22, 0xFF, 0xFE, 0x22, 0x5D]))
    } catch DecodingError.dataCorrupted(let context) {
        recorded = ["dataCorrupted", context.codingPath.count, context.underlyingError != nil]
    } catch {
        recorded = ["other error"]
    }
    r.record("outcome", recorded)
}
