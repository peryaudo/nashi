// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSExpression.encode(with:).
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_expression_encode(_ r: Recorder) {
    let _: (NSExpression) -> (NSCoder) -> Void = NSExpression.encode(with:)
    r.record("compiles", true)
}
