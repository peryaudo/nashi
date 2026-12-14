// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_expression_kind_function(_ r: Recorder) {
    let expression = NSExpression(forFunction: NSExpression.expressionForEvaluatedObject(), selectorName: "uppercaseString", arguments: nil)
    let context = NSMutableDictionary(dictionary: [String: Int]())
    r.record("property", expression.operand.expressionType.rawValue)
    r.record("withContext", expression.expressionValue(with: "sample", context: context) as? String)
    r.record("withoutContext", expression.expressionValue(with: "sample", context: nil) as? String)
}
