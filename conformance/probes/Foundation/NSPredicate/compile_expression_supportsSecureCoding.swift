// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSExpression.supportsSecureCoding.
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_expression_supportsSecureCoding(_ r: Recorder) {
    let _: () -> Bool = { NSExpression.supportsSecureCoding }
    r.record("compiles", true)
}
