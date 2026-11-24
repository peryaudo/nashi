// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_components_string_substring(_ r: Recorder) {
    let slice = "skip a=b=c".dropFirst(5)
    let separator = "<=>".dropFirst(1).dropLast(1)
    r.record("parts", slice.components(separatedBy: separator))
}
