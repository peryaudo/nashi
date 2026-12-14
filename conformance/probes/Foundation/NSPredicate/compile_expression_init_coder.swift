// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSExpression.init(coder:).
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_expression_init_coder(_ r: Recorder) {
    let _: (NSCoder) -> NSExpression? = NSExpression.init(coder:)
    r.record("compiles", true)
}
