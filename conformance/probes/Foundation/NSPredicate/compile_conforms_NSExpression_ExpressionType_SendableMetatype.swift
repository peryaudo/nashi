// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSExpression.ExpressionType:SendableMetatype.
import Foundation
import ProbeKit

private func require_compile_conforms_NSExpression_ExpressionType_SendableMetatype<T: SendableMetatype>(_ type: T.Type) {}

func probe_Foundation_NSPredicate_compile_conforms_NSExpression_ExpressionType_SendableMetatype(_ r: Recorder) {
    require_compile_conforms_NSExpression_ExpressionType_SendableMetatype(NSExpression.ExpressionType.self)
    r.record("compiles", true)
}
