// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_trimming_substring(_ r: Recorder) {
    let slice = "ab  mid  cd".dropFirst(2).dropLast(2)
    r.record("value", slice.trimmingCharacters(in: .whitespaces))
}
