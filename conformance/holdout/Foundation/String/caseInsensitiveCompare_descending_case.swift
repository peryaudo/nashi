// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_caseInsensitiveCompare_descending_case(_ r: Recorder) {
    r.record("value", "b".caseInsensitiveCompare("A").rawValue)
    r.record("reversed", "A".caseInsensitiveCompare("b").rawValue)
}
