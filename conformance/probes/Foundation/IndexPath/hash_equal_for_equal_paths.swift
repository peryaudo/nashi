// SPDX-License-Identifier: Apache-2.0
// equal paths hash equally within one process.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_hash_equal_for_equal_paths(_ r: Recorder) {
    let a = IndexPath(indexes: [1, 2])
    let c = IndexPath(index: 1).appending(2)
    let d = IndexPath(indexes: [1, 2, 3]).dropLast()
    let e = IndexPath(indexes: 1...2)
    r.record("a,c", a.hashValue == c.hashValue)
    r.record("a,d", a.hashValue == d.hashValue)
    r.record("a,e", a.hashValue == e.hashValue)
    r.record("setCount", Set([a, c, d, e]).count)
}
