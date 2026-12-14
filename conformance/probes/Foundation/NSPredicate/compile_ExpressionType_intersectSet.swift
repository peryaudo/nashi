// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSExpression.ExpressionType.intersectSet.
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_ExpressionType_intersectSet(_ r: Recorder) {
    let _: NSExpression.ExpressionType = NSExpression.ExpressionType.intersectSet
    r.record("compiles", true)
}
