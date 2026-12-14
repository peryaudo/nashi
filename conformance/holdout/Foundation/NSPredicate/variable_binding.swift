// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_variable_binding(_ r: Recorder) {
    let predicate = NSPredicate(format: "a == $v")
    let substituted = predicate.withSubstitutionVariables(["v": 8])
    r.record("original", predicate.predicateFormat)
    r.record("substituted", substituted.predicateFormat)
    r.record("matches", substituted.evaluate(with: ["a": 8]))
    r.record("misses", substituted.evaluate(with: ["a": 1]))
}
