// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSExpression.expressionType.
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_expressionType(_ r: Recorder) {
    let _: (NSExpression) -> NSExpression.ExpressionType = { $0.expressionType }
    r.record("compiles", true)
}
