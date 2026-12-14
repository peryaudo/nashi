// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_expression_kind_constant(_ r: Recorder) {
    let expression = NSExpression(forConstantValue: "sample")
    let context = NSMutableDictionary(dictionary: [String: Int]())
    r.record("property", expression.constantValue)
    r.record("withContext", expression.expressionValue(with: nil, context: context))
    r.record("withoutContext", expression.expressionValue(with: nil, context: nil))
}
