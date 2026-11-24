// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: the value the invalidValue error carries.
import Foundation
import ProbeKit

func probe_Foundation_JSONEncoder_encode_error_value_payload(_ r: Recorder) {
    let e = JSONEncoder()
    var isDouble = false
    var isNaN = false
    var hasUnderlying = false
    do {
        _ = try e.encode([Double.nan])
    } catch EncodingError.invalidValue(let value, let context) {
        if let d = value as? Double {
            isDouble = true
            isNaN = d.isNaN
        }
        hasUnderlying = context.underlyingError != nil
    } catch {
    }
    r.record("isDouble", isDouble)
    r.record("isNaN", isNaN)
    r.record("hasUnderlyingError", hasUnderlying)
}
