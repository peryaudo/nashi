// SPDX-License-Identifier: Apache-2.0
// index(after:) and index(before:) at valid positions.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_index_after_before_inside(_ r: Recorder) {
    let p: IndexPath = [1, 2]
    r.record("after0", p.index(after: 0))
    r.record("before2", p.index(before: 2))
    r.record("before1", p.index(before: 1))
}
