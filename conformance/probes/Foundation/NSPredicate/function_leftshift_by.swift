// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_function_leftshift_by(_ r: Recorder) {
    let expression = NSExpression(forFunction: "leftshift:by:", arguments: [NSExpression(forConstantValue: 3), NSExpression(forConstantValue: 2)])
    r.record("function", expression.function)
    let value = expression.expressionValue(with: nil, context: nil)
    r.record("value", (value as? NSNumber)?.doubleValue)
}
