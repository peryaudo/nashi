// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_expression_kind_self(_ r: Recorder) {
    let expression = NSExpression.expressionForEvaluatedObject()
    let context = NSMutableDictionary(dictionary: [String: Int]())
    r.record("property", expression.expressionType.rawValue)
    r.record("withContext", expression.expressionValue(with: "subject", context: context) as? String)
    r.record("withoutContext", expression.expressionValue(with: "subject", context: nil) as? String)
}
