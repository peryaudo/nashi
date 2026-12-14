// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_expression_kind_variable(_ r: Recorder) {
    let expression = NSExpression(forVariable: "item")
    let context = NSMutableDictionary(dictionary: ["item": 8])
    r.record("property", expression.variable)
    r.record("withContext", expression.expressionValue(with: nil, context: context) as? Int)
}
