// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_expression_block_alias(_ r: Recorder) {
    let expression = NSExpression(forBlock: { object, _, _ in
        (object as? Int ?? 0) * 2
    }, arguments: nil)
    r.record("value", expression.expressionValue(with: 4, context: nil) as? Int)
    r.record("directCall", expression.expressionBlock(3, [], nil) as? Int)
}
