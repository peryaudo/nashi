// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSExpression.constantValue.
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_constantValue(_ r: Recorder) {
    let _: (NSExpression) -> Any? = { $0.constantValue }
    r.record("compiles", true)
}
