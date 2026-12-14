// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_expression_kind_block(_ r: Recorder) {
    let expression = NSExpression(block: { object, arguments, context in (object as? Int ?? 0) + arguments.count + (context?["offset"] as? Int ?? 0) }, arguments: [NSExpression(forConstantValue: 5)])
    let context = NSMutableDictionary(dictionary: ["offset": 7])
    r.record("property", expression.arguments?.count)
    r.record("withContext", expression.expressionValue(with: 2, context: context) as? Int)
    r.record("withoutContext", expression.expressionValue(with: 2, context: nil) as? Int)
}
