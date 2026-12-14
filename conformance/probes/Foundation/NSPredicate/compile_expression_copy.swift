// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSExpression.copy(with:).
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_expression_copy(_ r: Recorder) {
    let _: (NSExpression) -> (NSZone?) -> Any = NSExpression.copy(with:)
    r.record("compiles", true)
}
