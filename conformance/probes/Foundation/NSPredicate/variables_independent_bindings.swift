// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_variables_independent_bindings(_ r: Recorder) {
    let template = NSPredicate(format: "a == $v")
    let first = template.withSubstitutionVariables(["v": 2])
    let second = template.withSubstitutionVariables(["v": 5])
    let objects = [["a": 2], ["a": 5], ["a": 7]]
    r.record("first", objects.map { first.evaluate(with: $0) })
    r.record("second", objects.map { second.evaluate(with: $0) })
    r.record("template", objects.map {
        template.evaluate(with: $0, substitutionVariables: ["v": 7])
    })
}
