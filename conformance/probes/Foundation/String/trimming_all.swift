// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_trimming_all(_ r: Recorder) {
    r.record("value", " \t \n".trimmingCharacters(in: .whitespacesAndNewlines))
}
