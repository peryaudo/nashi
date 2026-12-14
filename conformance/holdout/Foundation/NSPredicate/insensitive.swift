// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_insensitive(_ r: Recorder) {
    let predicate = NSPredicate(format: "a ==[cd] b")
    let objects: [Any?] = [["a": "Été", "b": "ete"], ["a": "côte", "b": "coté"], ["a": "café", "b": "the"]]
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
}
