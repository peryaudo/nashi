// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_commonPrefix_case_insensitive_lower_receiver(_ r: Recorder) {
    r.record("value", "swiFT".commonPrefix(with: "SWIfter", options: .caseInsensitive))
}
