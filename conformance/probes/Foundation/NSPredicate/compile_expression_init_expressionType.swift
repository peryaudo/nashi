// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSExpression.init(expressionType:).
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_expression_init_expressionType(_ r: Recorder) {
    let _: (NSExpression.ExpressionType) -> NSExpression = NSExpression.init(expressionType:)
    r.record("compiles", true)
}
