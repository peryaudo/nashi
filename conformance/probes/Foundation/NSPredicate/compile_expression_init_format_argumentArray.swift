// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSExpression.init(format:argumentArray:).
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_expression_init_format_argumentArray(_ r: Recorder) {
    let _: (String, [Any]) -> NSExpression = NSExpression.init(format:argumentArray:)
    r.record("compiles", true)
}
