// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSExpression.init(format:arguments:).
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_expression_init_format_arguments(_ r: Recorder) {
    let _: (String, CVaListPointer) -> NSExpression = NSExpression.init(format:arguments:)
    r.record("compiles", true)
}
