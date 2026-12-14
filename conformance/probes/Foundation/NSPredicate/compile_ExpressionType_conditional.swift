// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSExpression.ExpressionType.conditional.
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_ExpressionType_conditional(_ r: Recorder) {
    let _: NSExpression.ExpressionType = NSExpression.ExpressionType.conditional
    r.record("compiles", true)
}
