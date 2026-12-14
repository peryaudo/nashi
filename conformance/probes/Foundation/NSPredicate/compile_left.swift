// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSExpression.left.
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_left(_ r: Recorder) {
    let _: (NSExpression) -> NSExpression = { $0.left }
    r.record("compiles", true)
}
