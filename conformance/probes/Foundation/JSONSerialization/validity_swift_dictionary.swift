// SPDX-License-Identifier: Apache-2.0
// U29: isValidJSONObject for this input.
import Foundation
import ProbeKit

func probe_Foundation_JSONSerialization_validity_swift_dictionary(_ r: Recorder) {
    r.record("valid", JSONSerialization.isValidJSONObject(["a": 1, "b": true] as [String: Any]))
}
