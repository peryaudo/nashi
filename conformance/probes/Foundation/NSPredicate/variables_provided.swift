// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_variables_provided(_ r: Recorder) {
    let predicate = NSPredicate(format: "a == $v")
    r.record("before", true)
    r.record("matches", predicate.evaluate(with: ["a": 1], substitutionVariables: ["v": 1]))
}
