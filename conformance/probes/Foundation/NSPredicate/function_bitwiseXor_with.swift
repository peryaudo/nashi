// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_function_bitwiseXor_with(_ r: Recorder) {
    let expression = NSExpression(forFunction: "bitwiseXor:with:", arguments: [NSExpression(forConstantValue: 6), NSExpression(forConstantValue: 3)])
    r.record("function", expression.function)
    let value = expression.expressionValue(with: nil, context: nil)
    r.record("value", (value as? NSNumber)?.doubleValue)
}
