// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_comparison_any(_ r: Recorder) {
    let predicate = NSComparisonPredicate(
        leftExpression: NSExpression.expressionForEvaluatedObject(),
        rightExpression: NSExpression(forConstantValue: 4),
        modifier: .any, type: .greaterThan, options: []
    )
    let objects: [Any] = [[1, 5], [1, 3], [Int]()]
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
    r.record("modifier", predicate.comparisonPredicateModifier.rawValue)
    r.record("options", predicate.options.rawValue)
    r.record("hasSelector", predicate.customSelector != nil)
}
