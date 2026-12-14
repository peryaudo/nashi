// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSExpression.ExpressionType.keyPath.
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_ExpressionType_keyPath(_ r: Recorder) {
    let _: NSExpression.ExpressionType = NSExpression.ExpressionType.keyPath
    r.record("compiles", true)
}
