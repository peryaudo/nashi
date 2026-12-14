// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_selector_names_constructed(_ r: Recorder) {
    let operators: [NSComparisonPredicate.Operator] = [
        .lessThan, .lessThanOrEqualTo, .greaterThan, .greaterThanOrEqualTo,
        .equalTo, .notEqualTo, .matches, .like, .beginsWith, .endsWith,
        .in, .contains, .between,
    ]
    for operation in operators {
        let predicate = NSComparisonPredicate(
            leftExpression: NSExpression.expressionForEvaluatedObject(),
            rightExpression: NSExpression(forConstantValue: "x"),
            modifier: .direct, type: operation, options: []
        )
        r.record(String(operation.rawValue), predicate.customSelector.map(NSStringFromSelector))
    }
}
