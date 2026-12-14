// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_selector_name_explicit_operator(_ r: Recorder) {
    r.record("before", true)
    let predicate = NSComparisonPredicate(
        leftExpression: NSExpression.expressionForEvaluatedObject(),
        rightExpression: NSExpression(forConstantValue: "x"),
        modifier: .direct, type: .customSelector, options: []
    )
    r.record("name", predicate.customSelector.map(NSStringFromSelector))
}
