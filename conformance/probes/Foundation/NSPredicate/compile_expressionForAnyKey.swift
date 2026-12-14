// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSExpression.expressionForAnyKey().
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_expressionForAnyKey(_ r: Recorder) {
    let _: () -> NSExpression = NSExpression.expressionForAnyKey
    r.record("compiles", true)
}
