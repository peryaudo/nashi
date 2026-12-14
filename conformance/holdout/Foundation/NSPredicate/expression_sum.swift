// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_expression_sum(_ r: Recorder) {
    let expression = NSExpression(forFunction: "sum:", arguments: [NSExpression(forConstantValue: [6, 8, 10])])
    r.record("function", expression.function)
    let value = expression.expressionValue(with: nil, context: nil)
    r.record("value", (value as? NSNumber)?.doubleValue)
}
