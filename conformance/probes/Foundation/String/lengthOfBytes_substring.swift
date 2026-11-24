// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_String_lengthOfBytes_substring(_ r: Recorder) {
    let slice = "ab\u{E9}cd".dropFirst(1).dropLast(1)
    r.record("utf8", slice.lengthOfBytes(using: .utf8))
}
