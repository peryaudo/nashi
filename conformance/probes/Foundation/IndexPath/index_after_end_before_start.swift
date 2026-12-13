// SPDX-License-Identifier: Apache-2.0
// neighbors outside the range.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_index_after_end_before_start(_ r: Recorder) {
    let p: IndexPath = [1, 2]
    r.record("afterEnd", p.index(after: p.endIndex))
    r.record("beforeStart", p.index(before: p.startIndex))
    r.record("afterNegative", p.index(after: -5))
}
