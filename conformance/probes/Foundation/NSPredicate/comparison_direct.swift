// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_comparison_direct(_ r: Recorder) {
    let predicate = NSComparisonPredicate(
        leftExpression: NSExpression.expressionForEvaluatedObject(),
        rightExpression: NSExpression(forConstantValue: 4),
        modifier: .direct, type: .equalTo, options: []
    )
    let objects: [Any] = [3, 4, 5]
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
    r.record("modifier", predicate.comparisonPredicateModifier.rawValue)
    r.record("options", predicate.options.rawValue)
    r.record("hasSelector", predicate.customSelector != nil)
}
