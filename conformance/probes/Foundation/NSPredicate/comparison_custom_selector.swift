// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_comparison_custom_selector(_ r: Recorder) {
    let predicate = NSComparisonPredicate(
        leftExpression: NSExpression.expressionForEvaluatedObject(),
        rightExpression: NSExpression(forConstantValue: "pre"),
        customSelector: NSSelectorFromString("hasPrefix:")
    )
    r.record("operator", predicate.predicateOperatorType.rawValue)
    r.record("selector", predicate.customSelector.map(NSStringFromSelector))
    r.record("matches", ["prefix", "suffix", "pre"].map { predicate.evaluate(with: $0) })
}
