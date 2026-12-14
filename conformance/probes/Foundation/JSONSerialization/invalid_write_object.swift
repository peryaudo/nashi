// SPDX-License-Identifier: Apache-2.0
// U28: writing an array with an unsupported custom object.
import Foundation
import ProbeKit

private final class JSONObjectFixture: NSObject {}

func probe_Foundation_JSONSerialization_invalid_write_object(_ r: Recorder) {
    let object = [JSONObjectFixture()]
    r.record("isValidWithoutFragments", JSONSerialization.isValidJSONObject(object))
    do {
        let bytes = try JSONSerialization.data(withJSONObject: [NSNull()], options: [])
        r.record("neighborBytes", Array(bytes))
    } catch {
        let error = error as NSError
        r.record("neighborError", ["domain": error.domain, "code": error.code] as [String: Any])
    }
}
