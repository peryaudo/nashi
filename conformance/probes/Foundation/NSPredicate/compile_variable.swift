// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSExpression.variable.
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_variable(_ r: Recorder) {
    let _: (NSExpression) -> String = { $0.variable }
    r.record("compiles", true)
}
