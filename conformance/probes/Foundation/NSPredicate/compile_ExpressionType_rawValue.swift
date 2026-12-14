// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSExpression.ExpressionType.rawValue.
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_ExpressionType_rawValue(_ r: Recorder) {
    let _: (NSExpression.ExpressionType) -> UInt = { $0.rawValue }
    r.record("compiles", true)
}
