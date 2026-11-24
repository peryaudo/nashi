// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_caseInsensitiveCompare_equal(_ r: Recorder) {
    r.record("value", "Hello".caseInsensitiveCompare("hELLO").rawValue)
}
