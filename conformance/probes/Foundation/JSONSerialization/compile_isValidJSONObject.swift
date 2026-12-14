// SPDX-License-Identifier: Apache-2.0
// Compile probe for the method signature.
import Foundation
import ProbeKit

func probe_Foundation_JSONSerialization_compile_isValidJSONObject(_ r: Recorder) {
    let method: (Any) -> Bool = JSONSerialization.isValidJSONObject(_:)
    _ = method
    r.record("compiled", true)
}
