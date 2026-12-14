// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSExpression.operand.
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_operand(_ r: Recorder) {
    let _: (NSExpression) -> NSExpression = { $0.operand }
    r.record("compiles", true)
}
