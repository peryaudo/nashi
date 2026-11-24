// SPDX-License-Identifier: Apache-2.0
// intersection of sets without common members, or with an empty set, is empty.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_intersection_disjoint(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    r.record("disjoint", s.intersection([5, 6, 10]).isEmpty)
    r.record("withEmpty", s.intersection(IndexSet()).isEmpty)
}
