// SPDX-License-Identifier: Apache-2.0
// union of overlapping sets holds every member once.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_union_overlapping(_ r: Recorder) {
    let a: IndexSet = [1, 2, 3, 7]
    let b: IndexSet = [3, 4, 9]
    r.record("members", Array(a.union(b)))
}
