// SPDX-License-Identifier: Apache-2.0
// == with other constructions.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_equality_other_builds(_ r: Recorder) {
    let a = IndexPath(indexes: [4])
    let b = IndexPath() .appending(4)
    let c: IndexPath = [4, 5, 6]
    r.record("a==b", a == b)
    r.record("hash", a.hashValue == b.hashValue)
    r.record("c.dropLast.dropLast==a", c.dropLast().dropLast() == a)
    r.record("empty", IndexPath() == IndexPath(indexes: [Int]()))
}
