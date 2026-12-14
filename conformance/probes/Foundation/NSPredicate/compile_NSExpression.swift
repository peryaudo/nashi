// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSExpression.
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_NSExpression(_ r: Recorder) {
    let _: NSExpression.Type = NSExpression.self
    r.record("compiles", true)
}
