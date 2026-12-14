// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_expression_conditional_false(_ r: Recorder) {
    let expression = NSExpression(
        forConditional: NSPredicate(format: "SELF > 10"),
        trueExpression: NSExpression(forConstantValue: "large"),
        falseExpression: NSExpression(forConstantValue: "small")
    )
    r.record("falseBranch", expression.false.constantValue as? String)
    r.record("value", expression.expressionValue(with: 10, context: nil) as? String)
}
