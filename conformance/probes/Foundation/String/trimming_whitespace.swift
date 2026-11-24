// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_trimming_whitespace(_ r: Recorder) {
    r.record("value", "  hi \n".trimmingCharacters(in: .whitespacesAndNewlines))
}
