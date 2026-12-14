// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSExpression.ExpressionType.variable.
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_ExpressionType_variable(_ r: Recorder) {
    let _: NSExpression.ExpressionType = NSExpression.ExpressionType.variable
    r.record("compiles", true)
}
