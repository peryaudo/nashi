// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_caseInsensitiveCompare_words(_ r: Recorder) {
    r.record("value", "Swift Language".caseInsensitiveCompare("SWIFT LANGUAGE").rawValue)
}
