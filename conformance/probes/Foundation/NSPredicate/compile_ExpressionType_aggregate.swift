// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSExpression.ExpressionType.aggregate.
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_ExpressionType_aggregate(_ r: Recorder) {
    let _: NSExpression.ExpressionType = NSExpression.ExpressionType.aggregate
    r.record("compiles", true)
}
