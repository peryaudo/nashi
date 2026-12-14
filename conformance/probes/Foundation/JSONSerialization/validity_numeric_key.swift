// SPDX-License-Identifier: Apache-2.0
// U29: isValidJSONObject for this input.
import Foundation
import ProbeKit

func probe_Foundation_JSONSerialization_validity_numeric_key(_ r: Recorder) {
    r.record("valid", JSONSerialization.isValidJSONObject([1: 1] as NSDictionary))
}
