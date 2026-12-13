// SPDX-License-Identifier: Apache-2.0
// IndexPath as NSIndexPath: length, indexes, and back.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_bridge_to_ns_values(_ r: Recorder) {
    let ps: [IndexPath] = [[], [4], [1, 2], [1, 2, 3]]
    let ns = ps.map { $0 as NSIndexPath }
    r.record("lengths", ns.map { $0.length })
    r.record("indexes", ns.map { Array($0 as IndexPath) })
    r.record("roundtrip", zip(ps, ns).map { ($1 as IndexPath) == $0 })
}
