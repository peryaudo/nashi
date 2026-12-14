// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSExpression.predicate.
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_predicate(_ r: Recorder) {
    let _: (NSExpression) -> NSPredicate = { $0.predicate }
    r.record("compiles", true)
}
