// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_variables_constructed_compound(_ r: Recorder) {
    let lowerBound = NSComparisonPredicate(
        leftExpression: NSExpression.expressionForEvaluatedObject(),
        rightExpression: NSExpression(forVariable: "lower"),
        modifier: .direct, type: .greaterThanOrEqualTo, options: [])
    let upperBound = NSPredicate(format: "SELF < $upper")
    let template = NSCompoundPredicate(andPredicateWithSubpredicates: [lowerBound, upperBound])
    let inputs = [1, 2, 4, 5]
    let bindings: [String: Any] = ["lower": 2, "upper": 5]
    let bound = template.withSubstitutionVariables(bindings)
    r.record("bound", inputs.map { bound.evaluate(with: $0) })
    r.record("direct", inputs.map {
        template.evaluate(with: $0, substitutionVariables: bindings)
    })
}
