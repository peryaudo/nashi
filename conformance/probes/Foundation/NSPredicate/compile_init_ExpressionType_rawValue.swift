// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSExpression.ExpressionType.init(rawValue:).
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_init_ExpressionType_rawValue(_ r: Recorder) {
    let _: (UInt) -> NSExpression.ExpressionType? = NSExpression.ExpressionType.init(rawValue:)
    r.record("compiles", true)
}
