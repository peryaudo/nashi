// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_expression_kind_constant(_ r: Recorder) {
    let expression = NSExpression(forConstantValue: "sample")
    let context = NSMutableDictionary(dictionary: [String: Int]())
    r.record("property", expression.constantValue as? String)
    r.record("withContext", expression.expressionValue(with: nil, context: context) as? String)
    r.record("withoutContext", expression.expressionValue(with: nil, context: nil) as? String)
}
