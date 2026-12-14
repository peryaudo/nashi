// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_u23_nsrange_exact_end(_ r: Recorder) {
    let value = AttributedString("abc")
    let range = NSRange(location: 1, length: 2)
    r.record("matched", Range(range, in: value).map { String(value[$0].characters) })
}
