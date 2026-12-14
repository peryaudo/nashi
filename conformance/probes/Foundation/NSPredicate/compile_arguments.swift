// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSExpression.arguments.
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_arguments(_ r: Recorder) {
    let _: (NSExpression) -> [NSExpression]? = { $0.arguments }
    r.record("compiles", true)
}
