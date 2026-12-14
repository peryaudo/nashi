// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSExpression.ExpressionType.subquery.
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_ExpressionType_subquery(_ r: Recorder) {
    let _: NSExpression.ExpressionType = NSExpression.ExpressionType.subquery
    r.record("compiles", true)
}
