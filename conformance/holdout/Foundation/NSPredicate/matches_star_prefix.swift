// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_matches_star_prefix(_ r: Recorder) {
    let predicate = NSPredicate(format: "a LIKE b")
    let objects: [Any?] = [["a": "bookkeeper", "b": "*keeper"], ["a": "keeper", "b": "*keeper"], ["a": "keeperless", "b": "*keeper"]]
    r.record("format", predicate.predicateFormat)
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
