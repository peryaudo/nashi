// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_expression_format_path(_ r: Recorder) {
    let expression = NSExpression(format: "a.b")
    r.record("type", expression.expressionType.rawValue)
    if expression.expressionType == .function {
        r.record("function", expression.function)
    }
    let value = expression.expressionValue(with: ["a": ["b": 4]], context: nil)
    r.record("value", value as? Int)
}
