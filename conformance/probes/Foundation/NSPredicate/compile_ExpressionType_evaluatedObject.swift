// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSExpression.ExpressionType.evaluatedObject.
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_ExpressionType_evaluatedObject(_ r: Recorder) {
    let _: NSExpression.ExpressionType = NSExpression.ExpressionType.evaluatedObject
    r.record("compiles", true)
}
