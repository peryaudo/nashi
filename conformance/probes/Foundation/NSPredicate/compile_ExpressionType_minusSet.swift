// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSExpression.ExpressionType.minusSet.
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_ExpressionType_minusSet(_ r: Recorder) {
    let _: NSExpression.ExpressionType = NSExpression.ExpressionType.minusSet
    r.record("compiles", true)
}
