// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSExpression.expressionForEvaluatedObject().
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_expressionForEvaluatedObject(_ r: Recorder) {
    let _: () -> NSExpression = NSExpression.expressionForEvaluatedObject
    r.record("compiles", true)
}
