// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_function_rightshift_by(_ r: Recorder) {
    let expression = NSExpression(forFunction: "rightshift:by:", arguments: [NSExpression(forConstantValue: 9), NSExpression(forConstantValue: 2)])
    r.record("function", expression.function)
    let value = expression.expressionValue(with: nil, context: nil)
    r.record("value", (value as? NSNumber)?.doubleValue)
}
