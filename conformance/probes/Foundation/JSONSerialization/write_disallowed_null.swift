// SPDX-License-Identifier: Apache-2.0
// U25/U28: outcome for a scalar with empty options.
import Foundation
import ProbeKit

func probe_Foundation_JSONSerialization_write_disallowed_null(_ r: Recorder) {
    let object = NSNull()
    r.record("isValidWithoutFragments", JSONSerialization.isValidJSONObject(object))
    do {
        let bytes = try JSONSerialization.data(withJSONObject: object, options: [.fragmentsAllowed])
        r.record("neighborBytes", Array(bytes))
    } catch {
        let error = error as NSError
        r.record("neighborError", ["domain": error.domain, "code": error.code] as [String: Any])
    }
}
