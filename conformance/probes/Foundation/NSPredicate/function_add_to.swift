// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_function_add_to(_ r: Recorder) {
    let expression = NSExpression(forFunction: "add:to:", arguments: [NSExpression(forConstantValue: 2), NSExpression(forConstantValue: 3)])
    r.record("function", expression.function)
    let value = expression.expressionValue(with: nil, context: nil)
    r.record("value", (value as? NSNumber)?.doubleValue)
}
