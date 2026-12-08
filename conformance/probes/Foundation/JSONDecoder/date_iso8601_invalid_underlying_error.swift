// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_date_iso8601_invalid_underlying_error(_ r: Recorder) {
    let decoder = JSONDecoder()
    decoder.dateDecodingStrategy = .iso8601
    var recorded: [Any] = ["decoded"]
    do {
        _ = try decoder.decode([Date].self, from: Data(#"["not a date"]"#.utf8))
    } catch DecodingError.dataCorrupted(let context) {
        recorded = ["dataCorrupted", context.codingPath.map { $0.stringValue }, context.underlyingError == nil]
    } catch {
        recorded = ["other error"]
    }
    r.record("outcome", recorded)
}
