// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_trail_elevation_markers(_ r: Recorder) {
    let predicate = NSPredicate(format: "elevation < 5")
    let objects: [Any?] = [["elevation": -2], ["elevation": 5.5]]
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
