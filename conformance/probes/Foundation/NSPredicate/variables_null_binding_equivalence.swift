// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_variables_null_binding_equivalence(_ r: Recorder) {
    let template = NSPredicate(format: "a == $v")
    let bindings = ["v": NSNull()]
    let bound = template.withSubstitutionVariables(bindings)
    let objects: [[String: Any]] = [[:], ["a": NSNull()], ["a": 0]]
    r.record("direct", objects.map {
        template.evaluate(with: $0, substitutionVariables: bindings)
    })
    r.record("bound", objects.map { bound.evaluate(with: $0) })
}
