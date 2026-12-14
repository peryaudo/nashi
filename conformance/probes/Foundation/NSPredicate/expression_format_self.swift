// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_expression_format_self(_ r: Recorder) {
    let expression = NSExpression(format: "SELF")
    r.record("type", expression.expressionType.rawValue)
    if expression.expressionType == .function {
        r.record("function", expression.function)
    }
    let value = expression.expressionValue(with: "object", context: nil)
    r.record("value", value as? String)
}
