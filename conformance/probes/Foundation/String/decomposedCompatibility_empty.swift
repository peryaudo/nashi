// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_decomposedCompatibility_empty(_ r: Recorder) {
    r.record("value", "".decomposedStringWithCompatibilityMapping)
}
