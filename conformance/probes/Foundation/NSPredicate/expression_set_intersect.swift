// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_expression_set_intersect(_ r: Recorder) {
    let left = NSExpression(forConstantValue: NSSet(array: [1, 2]))
    let right = NSExpression(forConstantValue: [2, 3])
    let expression = NSExpression(forIntersectSet: left, with: right)
    for (index, context) in ([nil, NSMutableDictionary()] as [NSMutableDictionary?]).enumerated() {
        let set = expression.expressionValue(with: nil, context: context) as? NSSet
        r.record("result" + String(index), set?.allObjects.compactMap { $0 as? Int }.sorted())
    }
    r.record("left", expression.left.expressionType.rawValue)
    r.record("right", expression.right.expressionType.rawValue)
}
