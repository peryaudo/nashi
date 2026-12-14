// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_expression_format_variable(_ r: Recorder) {
    let expression = NSExpression(format: "$v")
    r.record("type", expression.expressionType.rawValue)
    if expression.expressionType == .function {
        r.record("function", expression.function)
    }
    let value = expression.expressionValue(with: nil, context: NSMutableDictionary(dictionary: ["v": 7]))
    r.record("value", value as? Int)
}
