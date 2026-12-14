// SPDX-License-Identifier: Apache-2.0
// U29: isValidJSONObject for this input.
import Foundation
import ProbeKit

private final class JSONObjectFixture: NSObject {}

func probe_Foundation_JSONSerialization_validity_object(_ r: Recorder) {
    r.record("valid", JSONSerialization.isValidJSONObject([JSONObjectFixture()]))
}
