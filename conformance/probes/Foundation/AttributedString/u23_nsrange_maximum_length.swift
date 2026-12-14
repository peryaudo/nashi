// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_u23_nsrange_maximum_length(_ r: Recorder) {
    let value = AttributedString("abc")
    let range = NSRange(location: 0, length: Int.max)
    r.record("isNil", Range(range, in: value) == nil)
}
