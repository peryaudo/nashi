// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_expression_kind_conditional(_ r: Recorder) {
    let expression = NSExpression(forConditional: NSPredicate(format: "SELF > 2"), trueExpression: NSExpression(forConstantValue: "high"), falseExpression: NSExpression(forConstantValue: "low"))
    let context = NSMutableDictionary(dictionary: [String: Int]())
    r.record("property", expression.true.constantValue as? String)
    r.record("withContext", expression.expressionValue(with: 3, context: context) as? String)
    r.record("withoutContext", expression.expressionValue(with: 3, context: nil) as? String)
}
