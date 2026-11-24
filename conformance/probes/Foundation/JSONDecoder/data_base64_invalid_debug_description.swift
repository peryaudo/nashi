// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_JSONDecoder_data_base64_invalid_debug_description(_ r: Recorder) {
    var description = "decoded"
    do {
        _ = try JSONDecoder().decode([Data].self, from: Data(#"["***"]"#.utf8))
    } catch DecodingError.dataCorrupted(let context) {
        description = context.debugDescription
    } catch {
        description = "other error"
    }
    r.record("debugDescription", description)
}
