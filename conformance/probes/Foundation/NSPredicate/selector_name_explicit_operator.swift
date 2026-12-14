// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_selector_name_explicit_operator(_ r: Recorder) {
    let left = NSExpression.expressionForEvaluatedObject()
    let right = NSExpression(forConstantValue: "x")
    let predicate = NSComparisonPredicate(
        leftExpression: left, rightExpression: right,
        customSelector: NSSelectorFromString("hasPrefix:")
    )
    r.record("usesCustomOperator", predicate.predicateOperatorType == .customSelector)
    r.record("name", predicate.customSelector.map(NSStringFromSelector))
}
