// SPDX-License-Identifier: Apache-2.0
// S8: sortedArrayHint of an empty array: count and isEmpty.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_s8_hint_empty(_ r: Recorder) {
    let h = NSArray().sortedArrayHint
    r.record("count", h.count)
    r.record("is_empty", h.isEmpty)
}
