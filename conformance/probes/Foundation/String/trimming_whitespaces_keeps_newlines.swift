// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_trimming_whitespaces_keeps_newlines(_ r: Recorder) {
    r.record("value", " \n a \n ".trimmingCharacters(in: .whitespaces))
}
