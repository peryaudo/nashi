// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSExpression.ExpressionType.function.
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_ExpressionType_function(_ r: Recorder) {
    let _: NSExpression.ExpressionType = NSExpression.ExpressionType.function
    r.record("compiles", true)
}
