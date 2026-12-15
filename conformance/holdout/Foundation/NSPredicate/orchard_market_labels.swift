// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_orchard_market_labels(_ r: Recorder) {
    let predicate = NSPredicate(format: "a ==[cd] b")
    let objects: [Any?] = [["a": "PÊCHE", "b": "peche"], ["a": "Crème", "b": "CREME"], ["a": "Pêche", "b": "Poire"]]
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
