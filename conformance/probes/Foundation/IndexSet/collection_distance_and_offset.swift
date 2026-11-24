// SPDX-License-Identifier: Apache-2.0
// Collection distance and offset arithmetic over the indexes.
import Foundation
import ProbeKit

func probe_Foundation_IndexSet_collection_distance_and_offset(_ r: Recorder) {
    let s: IndexSet = [1, 2, 3, 4, 7, 8, 9, 13]
    r.record("distance", s.distance(from: s.startIndex, to: s.endIndex))
    r.record("offsetBy5", s[s.index(s.startIndex, offsetBy: 5)])
}
