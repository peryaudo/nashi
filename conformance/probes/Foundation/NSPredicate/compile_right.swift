// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSExpression.right.
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_right(_ r: Recorder) {
    let _: (NSExpression) -> NSExpression = { $0.right }
    r.record("compiles", true)
}
