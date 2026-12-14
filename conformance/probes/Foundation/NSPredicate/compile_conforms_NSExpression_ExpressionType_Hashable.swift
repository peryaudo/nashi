// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSExpression.ExpressionType:Hashable.
import Foundation
import ProbeKit

private func require_compile_conforms_NSExpression_ExpressionType_Hashable<T: Hashable>(_ type: T.Type) {}

func probe_Foundation_NSPredicate_compile_conforms_NSExpression_ExpressionType_Hashable(_ r: Recorder) {
    require_compile_conforms_NSExpression_ExpressionType_Hashable(NSExpression.ExpressionType.self)
    r.record("compiles", true)
}
