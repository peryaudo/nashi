// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSExpression.init(format:_:).
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_expression_init_format_variadic(_ r: Recorder) {
    let _: (String, any CVarArg) -> NSExpression = { NSExpression(format: $0, $1) }
    r.record("compiles", true)
}
