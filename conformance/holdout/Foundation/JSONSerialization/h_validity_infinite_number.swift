// SPDX-License-Identifier: Apache-2.0
// U29: validation behavior on a second input.
import Foundation
import ProbeKit

func probe_Foundation_JSONSerialization_h_validity_infinite_number(_ r: Recorder) {
    r.record("valid", JSONSerialization.isValidJSONObject([-Double.infinity]))
}
