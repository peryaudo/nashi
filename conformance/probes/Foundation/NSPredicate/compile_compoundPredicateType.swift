// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSCompoundPredicate.compoundPredicateType.
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_compoundPredicateType(_ r: Recorder) {
    let _: (NSCompoundPredicate) -> NSCompoundPredicate.LogicalType = { $0.compoundPredicateType }
    r.record("compiles", true)
}
