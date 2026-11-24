// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_caseInsensitiveCompare_substring(_ r: Recorder) {
    let slice = "xxABCxx".dropFirst(2).dropLast(2)
    r.record("value", slice.caseInsensitiveCompare("abc").rawValue)
}
