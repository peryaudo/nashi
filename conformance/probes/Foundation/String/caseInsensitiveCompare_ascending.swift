// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_caseInsensitiveCompare_ascending(_ r: Recorder) {
    r.record("value", "apple".caseInsensitiveCompare("BANANA").rawValue)
}
