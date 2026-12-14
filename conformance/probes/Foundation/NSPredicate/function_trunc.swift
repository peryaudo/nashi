// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_function_trunc(_ r: Recorder) {
    let expression = NSExpression(forFunction: "trunc:", arguments: [NSExpression(forConstantValue: -1.75)])
    r.record("function", expression.function)
    let value = expression.expressionValue(with: nil, context: nil)
    r.record("value", (value as? NSNumber)?.doubleValue)
}
