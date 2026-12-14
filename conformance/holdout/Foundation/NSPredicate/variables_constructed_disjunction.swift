// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_variables_constructed_disjunction(_ r: Recorder) {
    let lowerTail = NSComparisonPredicate(
        leftExpression: NSExpression.expressionForEvaluatedObject(),
        rightExpression: NSExpression(forVariable: "low"),
        modifier: .direct, type: .lessThan, options: [])
    let upperTail = NSPredicate(format: "SELF >= $high")
    let template = NSCompoundPredicate(orPredicateWithSubpredicates: [lowerTail, upperTail])
    let inputs = [-3, -2, 4, 5]
    let bindings: [String: Any] = ["low": -2, "high": 5]
    let bound = template.withSubstitutionVariables(bindings)
    r.record("bound", inputs.map { bound.evaluate(with: $0) })
    r.record("direct", inputs.map {
        template.evaluate(with: $0, substitutionVariables: bindings)
    })
}
