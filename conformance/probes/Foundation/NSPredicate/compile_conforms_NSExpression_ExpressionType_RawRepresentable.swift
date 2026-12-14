// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSExpression.ExpressionType:RawRepresentable.
import Foundation
import ProbeKit

private func require_compile_conforms_NSExpression_ExpressionType_RawRepresentable<T: RawRepresentable>(_ type: T.Type) {}

func probe_Foundation_NSPredicate_compile_conforms_NSExpression_ExpressionType_RawRepresentable(_ r: Recorder) {
    require_compile_conforms_NSExpression_ExpressionType_RawRepresentable(NSExpression.ExpressionType.self)
    r.record("compiles", true)
}
