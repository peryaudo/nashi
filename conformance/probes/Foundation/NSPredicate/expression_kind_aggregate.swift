// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_expression_kind_aggregate(_ r: Recorder) {
    let expression = NSExpression(forAggregate: [NSExpression(forConstantValue: 2), NSExpression.expressionForEvaluatedObject()])
    let context = NSMutableDictionary(dictionary: [String: Int]())
    r.record("property", (expression.collection as? [NSExpression])?.count)
    r.record("withContext", expression.expressionValue(with: 5, context: context) as? [Int])
    r.record("withoutContext", expression.expressionValue(with: 5, context: nil) as? [Int])
}
