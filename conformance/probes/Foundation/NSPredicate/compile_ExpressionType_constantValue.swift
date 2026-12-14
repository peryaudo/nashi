// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSExpression.ExpressionType.constantValue.
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_ExpressionType_constantValue(_ r: Recorder) {
    let _: NSExpression.ExpressionType = NSExpression.ExpressionType.constantValue
    r.record("compiles", true)
}
