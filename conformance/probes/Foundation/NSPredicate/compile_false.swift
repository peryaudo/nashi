// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSExpression.false.
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_false(_ r: Recorder) {
    let _: (NSExpression) -> NSExpression = { $0.`false` }
    r.record("compiles", true)
}
