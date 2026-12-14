// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSExpression.ExpressionType.anyKey.
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_ExpressionType_anyKey(_ r: Recorder) {
    let _: NSExpression.ExpressionType = NSExpression.ExpressionType.anyKey
    r.record("compiles", true)
}
