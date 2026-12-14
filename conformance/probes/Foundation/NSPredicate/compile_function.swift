// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSExpression.function.
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_function(_ r: Recorder) {
    let _: (NSExpression) -> String = { $0.function }
    r.record("compiles", true)
}
