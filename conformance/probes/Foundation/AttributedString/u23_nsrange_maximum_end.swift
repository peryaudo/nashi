// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_u23_nsrange_maximum_end(_ r: Recorder) {
    let value = AttributedString("abc")
    let range = NSRange(location: 1, length: Int.max - 1)
    r.record("isNil", Range(range, in: value) == nil)
}
