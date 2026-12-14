// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_function_noindex(_ r: Recorder) {
    let expression = NSExpression(forFunction: "noindex:", arguments: [NSExpression(forConstantValue: 4)])
    r.record("function", expression.function)
    let value = expression.expressionValue(with: nil, context: nil)
    r.record("value", (value as? NSNumber)?.doubleValue)
}
