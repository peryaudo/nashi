// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the debug description of the invalidValue error for an infinite number.
import Foundation
import ProbeKit

func probe_Foundation_JSONEncoder_encode_error_debug_description(_ r: Recorder) {
    let e = JSONEncoder()
    var text: String? = nil
    do {
        _ = try e.encode([Double.infinity])
    } catch EncodingError.invalidValue(_, let context) {
        text = context.debugDescription
    } catch {
        text = "other error"
    }
    r.record("debugDescription", text)
}
