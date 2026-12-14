// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSExpression.ExpressionType.unionSet.
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_ExpressionType_unionSet(_ r: Recorder) {
    let _: NSExpression.ExpressionType = NSExpression.ExpressionType.unionSet
    r.record("compiles", true)
}
