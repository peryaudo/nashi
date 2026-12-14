// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSExpression.ExpressionType.block.
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_ExpressionType_block(_ r: Recorder) {
    let _: NSExpression.ExpressionType = NSExpression.ExpressionType.block
    r.record("compiles", true)
}
