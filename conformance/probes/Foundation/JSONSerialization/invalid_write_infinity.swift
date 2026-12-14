// SPDX-License-Identifier: Apache-2.0
// U27/U28: outcome for an unsupported input object.
import Foundation
import ProbeKit

func probe_Foundation_JSONSerialization_invalid_write_infinity(_ r: Recorder) {
    let object = [Double.infinity]
    r.record("isValidWithoutFragments", JSONSerialization.isValidJSONObject(object))
    do {
        let bytes = try JSONSerialization.data(withJSONObject: [Double.greatestFiniteMagnitude], options: [])
        r.record("neighborBytes", Array(bytes))
    } catch {
        let error = error as NSError
        r.record("neighborError", ["domain": error.domain, "code": error.code] as [String: Any])
    }
}
