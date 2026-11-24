// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_components_set_whitespace(_ r: Recorder) {
    r.record("parts", "a b\tc\nd".components(separatedBy: .whitespacesAndNewlines))
}
