// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSExpression.ExpressionType:Equatable.
import Foundation
import ProbeKit

private func require_compile_conforms_NSExpression_ExpressionType_Equatable<T: Equatable>(_ type: T.Type) {}

func probe_Foundation_NSPredicate_compile_conforms_NSExpression_ExpressionType_Equatable(_ r: Recorder) {
    require_compile_conforms_NSExpression_ExpressionType_Equatable(NSExpression.ExpressionType.self)
    r.record("compiles", true)
}
