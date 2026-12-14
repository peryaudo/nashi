// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSExpression.true.
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_true(_ r: Recorder) {
    let _: (NSExpression) -> NSExpression = { $0.`true` }
    r.record("compiles", true)
}
