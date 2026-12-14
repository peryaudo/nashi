// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSExpression.ExpressionType.
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_type_ExpressionType(_ r: Recorder) {
    let _: NSExpression.ExpressionType.Type = NSExpression.ExpressionType.self
    r.record("compiles", true)
}
