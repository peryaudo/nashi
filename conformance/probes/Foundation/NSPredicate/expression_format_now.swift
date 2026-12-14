// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_expression_format_now(_ r: Recorder) {
    let expression = NSExpression(format: "now()")
    r.record("type", expression.expressionType.rawValue)
    if expression.expressionType == .function {
        r.record("function", expression.function)
    }
    let value = expression.expressionValue(with: nil, context: nil)
    r.record("value", value is Date)
}
