// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_expression_kind_subquery(_ r: Recorder) {
    let expression = NSExpression(forSubquery: NSExpression.expressionForEvaluatedObject(), usingIteratorVariable: "item", predicate: NSPredicate(format: "$item > 2"))
    let context = NSMutableDictionary(dictionary: ["item": 99])
    r.record("property", expression.predicate.predicateFormat)
    r.record("withContext", expression.expressionValue(with: [1, 3, 4], context: context))
    r.record("withoutContext", expression.expressionValue(with: [1, 3, 4], context: nil))
    r.record("restored", context["item"] as? Int)
}
