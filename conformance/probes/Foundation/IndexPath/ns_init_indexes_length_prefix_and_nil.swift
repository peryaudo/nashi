// SPDX-License-Identifier: Apache-2.0
// init(indexes:length:) with shorter length and nil.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_ns_init_indexes_length_prefix_and_nil(_ r: Recorder) {
    let a = NSIndexPath(indexes: [1, 2, 3], length: 2)
    let n = NSIndexPath(indexes: nil, length: 0)
    r.record("prefix", [a.length, a.index(atPosition: 0), a.index(atPosition: 1), a.index(atPosition: 2) == NSNotFound ? -1 : 0])
    r.record("nilLength", n.length)
}
