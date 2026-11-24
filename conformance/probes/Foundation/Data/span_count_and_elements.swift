// SPDX-License-Identifier: Apache-2.0
// span gives the bytes in order.
import Foundation
import ProbeKit

func probe_Foundation_Data_span_count_and_elements(_ r: Recorder) {
    let d = Data([1, 2, 3])
    let s = d.span
    r.record("count", s.count)
    r.record("bytes", [s[0], s[1], s[2]])
}
