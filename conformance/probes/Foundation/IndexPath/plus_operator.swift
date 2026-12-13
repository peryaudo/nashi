// SPDX-License-Identifier: Apache-2.0
// + of paths.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_plus_operator(_ r: Recorder) {
    let ps: [IndexPath] = [[], [3], [3, 4]]
    var out: [[Int]] = []
    for l in [IndexPath(), IndexPath(indexes: [1, 2])] {
        for rr in ps { out.append(Array(l + rr)) }
    }
    r.record("sums", out)
}
