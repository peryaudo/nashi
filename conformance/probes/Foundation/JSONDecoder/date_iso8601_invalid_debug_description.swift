// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_date_iso8601_invalid_debug_description(_ r: Recorder) {
    let decoder = JSONDecoder()
    decoder.dateDecodingStrategy = .iso8601
    var description = "decoded"
    do {
        _ = try decoder.decode([Date].self, from: Data(#"["yesterday"]"#.utf8))
    } catch DecodingError.dataCorrupted(let context) {
        description = context.debugDescription
    } catch {
        description = "other error"
    }
    r.record("debugDescription", description)
}
