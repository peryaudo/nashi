// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_function_raise_toPower(_ r: Recorder) {
    let expression = NSExpression(forFunction: "raise:toPower:", arguments: [NSExpression(forConstantValue: 3), NSExpression(forConstantValue: 2)])
    r.record("function", expression.function)
    let value = expression.expressionValue(with: nil, context: nil)
    r.record("value", (value as? NSNumber)?.doubleValue)
}
