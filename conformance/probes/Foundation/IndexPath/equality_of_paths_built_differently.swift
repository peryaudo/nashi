// SPDX-License-Identifier: Apache-2.0
// == of equal index lists built in several ways.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_equality_of_paths_built_differently(_ r: Recorder) {
    let a = IndexPath(indexes: [1, 2])
    let b: IndexPath = [1, 2]
    let c = IndexPath(index: 1).appending(2)
    let d = IndexPath(indexes: [1, 2, 3]).dropLast()
    let e = IndexPath(indexes: 1...2)
    r.record("a==b", a == b)
    r.record("a==c", a == c)
    r.record("a==d", a == d)
    r.record("a==e", a == e)
    r.record("a==other", a == IndexPath(indexes: [2, 1]))
}
