// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_expression_unbound_variable(_ r: Recorder) {
    let expression = NSExpression(forVariable: "item")
    r.record("before", true)
    r.record("value", expression.expressionValue(with: nil, context: nil))
}
