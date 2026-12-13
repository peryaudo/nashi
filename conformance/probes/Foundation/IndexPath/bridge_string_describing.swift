// SPDX-License-Identifier: Apache-2.0
// String(describing:) of a bridged object against NSIndexPath's.
import Foundation
import ProbeKit

func probe_Foundation_IndexPath_bridge_string_describing(_ r: Recorder) {
    let ps: [IndexPath] = [[], [1], [1, 2]]
    let ns = ps.map { $0 as NSIndexPath }
    r.record("bridged", ns.map { String(describing: $0) })
    r.record("direct", ns.map { $0.description })
    r.record("same", ns.map { String(describing: $0) == $0.description })
}
