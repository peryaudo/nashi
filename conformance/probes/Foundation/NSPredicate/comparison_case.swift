// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_comparison_case(_ r: Recorder) {
    let predicate = NSComparisonPredicate(
        leftExpression: NSExpression.expressionForEvaluatedObject(),
        rightExpression: NSExpression(forConstantValue: "PR"),
        modifier: .direct, type: .beginsWith, options: [.caseInsensitive]
    )
    let objects: [Any] = ["prefix", "Project", "", "suffix"]
    r.record("matches", objects.map { predicate.evaluate(with: $0) })
    r.record("modifier", predicate.comparisonPredicateModifier.rawValue)
    r.record("options", predicate.options.rawValue)
    r.record("hasSelector", predicate.customSelector != nil)
}
