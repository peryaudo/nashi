// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_data_base64_invalid_underlying_error(_ r: Recorder) {
    var recorded: [Any] = ["decoded"]
    do {
        _ = try JSONDecoder().decode([Data].self, from: Data(#"["***"]"#.utf8))
    } catch DecodingError.dataCorrupted(let context) {
        recorded = ["dataCorrupted", context.codingPath.map { $0.stringValue }, context.underlyingError == nil]
    } catch {
        recorded = ["other error"]
    }
    r.record("outcome", recorded)
}
