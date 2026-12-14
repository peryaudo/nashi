// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_function_modulus_by(_ r: Recorder) {
    let expression = NSExpression(forFunction: "modulus:by:", arguments: [NSExpression(forConstantValue: 7), NSExpression(forConstantValue: 2)])
    r.record("function", expression.function)
    let value = expression.expressionValue(with: nil, context: nil)
    r.record("value", (value as? NSNumber)?.doubleValue)
}
